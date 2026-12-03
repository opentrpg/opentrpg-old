using OpenTrpg.Core.Application.Requirements;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed partial class LevelUpPlanner
{
    public static CharacterChoice? InitialClassChoice(Dnd5eCharacter character, string classIndex, string key) =>
        character.LevelChoice(classIndex, 1, key)
        ?? character.Choices.Where(c => c.ClassIndex == classIndex && c.Key == key).OrderBy(c => c.Level).ThenBy(c => c.CreatedAt).FirstOrDefault();

    public static IEnumerable<string> PickedIndexes(ChoiceSelection selection) =>
        selection.Feat is { } feat ? [.. selection.Selected.Select(i => i.Index), feat.Index] : selection.Selected.Select(i => i.Index);

    public static bool IsInitialClassRule(LevelChoiceRule rule) =>
        rule.Level == 1 && rule.SubclassIndex is null && rule.Kind != LevelChoiceKind.Subclass;

    public async Task<InitialClassPlan?> BuildInitialClassAsync(
        Dnd5eCharacter character,
        IReadOnlySet<string> pendingPicks,
        CancellationToken cancellationToken = default,
        IReadOnlyDictionary<string, IReadOnlyList<string>>? pendingChoices = null)
    {
        ArgumentNullException.ThrowIfNull(character);
        ArgumentNullException.ThrowIfNull(pendingPicks);
        if (character.OrderedClasses.FirstOrDefault() is not { } entry)
        {
            return null;
        }

        var rules = (await catalog.ListLevelChoiceRulesAsync(entry.ClassIndex, cancellationToken)).Where(IsInitialClassRule).ToList();
        if (rules.Count == 0)
        {
            return null;
        }

        var allClasses = await catalog.ListClassesAsync(cancellationToken);
        var definition = allClasses.FirstOrDefault(c => c.Index == entry.ClassIndex) ?? await catalog.GetClassAsync(entry.ClassIndex, cancellationToken);
        if (definition is null)
        {
            return null;
        }

        var sheet = await sheets.CalculateAsync(character, cancellationToken);
        var classLevel = (await catalog.ListClassLevelsAsync(definition.Index, cancellationToken)).FirstOrDefault(l => l.Level == 1);
        var subclasses = await catalog.ListSubclassesAsync(definition.Index, cancellationToken);
        var own = character.Choices
            .Where(c => c.ClassIndex == definition.Index && c.Key != CharacterChoice.HitPointsKey)
            .Select(c => c.Key)
            .Distinct(StringComparer.Ordinal)
            .Select(k => (Key: k, Choice: InitialClassChoice(character, definition.Index, k)))
            .Where(k => k.Choice is not null)
            .ToDictionary(
                k => k.Key,
                k => (IReadOnlySet<string>)PickedIndexes(k.Choice!.Selection).ToHashSet(StringComparer.Ordinal),
                StringComparer.Ordinal);
        var (choices, _) = await PlanChoicesAsync(
            new ChoicesInput(character, sheet, definition, entry.SubclassIndex, 1, character.TotalLevel, LevelChoiceOrder.Sort(rules), classLevel, subclasses, allClasses, pendingPicks, pendingChoices, own),
            cancellationToken);
        return new InitialClassPlan(definition, sheet, choices);
    }

    private async Task<List<LevelUpFeatureDto>> AutomaticFeaturesAsync(
        string classIndex,
        string? subclass,
        int newLevel,
        ClassLevel? classLevel,
        IReadOnlyList<LevelChoiceRule> rules,
        IReadOnlyList<SubclassDefinition> subclasses,
        CancellationToken cancellationToken)
    {
        var subclassIndexes = subclass is not null
            ? [subclass]
            : rules.Any(r => r.Kind == LevelChoiceKind.Subclass) ? subclasses.Select(s => s.Index).ToList() : [];
        var subclassLevels = (await catalog.ListSubclassLevelsAsync(subclassIndexes, cancellationToken)).Where(l => l.Level == newLevel).ToList();
        var indexes = (classLevel?.FeatureIndexes ?? []).Concat(subclassLevels.SelectMany(l => l.FeatureIndexes)).Distinct(StringComparer.Ordinal).ToList();
        var features = (await catalog.ListFeaturesByIndexAsync(indexes, cancellationToken)).ToDictionary(f => f.Index, StringComparer.Ordinal);

        LevelUpFeatureDto? Dto(string index, string? subclassIndex) =>
            features.TryGetValue(index, out var feature)
                ? new LevelUpFeatureDto(classIndex, subclassIndex, newLevel, new LevelUpFeatureInfoDto(feature.Index, feature.Name, feature.Description) { Source = feature.Source, LocalizedJson = feature.LocalizedJson })
                : null;

        return [
            .. (classLevel?.FeatureIndexes ?? []).Select(i => Dto(i, null)).OfType<LevelUpFeatureDto>(),
            .. subclassLevels.SelectMany(l => l.FeatureIndexes.Select(i => Dto(i, l.SubclassIndex))).OfType<LevelUpFeatureDto>(),
        ];
    }

    private static LevelUpSpellcastingDto? Spellcasting(Dnd5eCharacter character, ClassDefinition definition, ClassLevel? classLevel, int newLevel, IReadOnlyList<SpellDefinition> spells)
    {
        if (definition.SpellcastingAbility is null || classLevel is null)
        {
            return null;
        }

        var levels = spells.ToDictionary(s => s.Index, s => s.Level, StringComparer.Ordinal);
        var own = character.Spells.Where(s => s.ClassIndex == definition.Index && !s.AlwaysPrepared).ToList();
        return new LevelUpSpellcastingDto(
            definition.Index,
            definition.SpellcastingAbility,
            definition.IsPactCaster,
            classLevel.CantripsKnown,
            classLevel.SpellsKnown,
            ClassMaxSpellLevel(definition, classLevel),
            own.Count(s => levels.GetValueOrDefault(s.SpellIndex, -1) == 0),
            own.Count(s => levels.GetValueOrDefault(s.SpellIndex, -1) > 0),
            classLevel.SpellSlots,
            definition.PreparesSpells && ClassMaxSpellLevel(definition, classLevel) > 0);
    }

    private static LevelUpSpellcastingDto? SubclassSpellcasting(
        Dnd5eCharacter character,
        ClassDefinition definition,
        SubclassSpellcasting? casting,
        ClassLevel? classLevel,
        int newLevel,
        IReadOnlyList<SpellDefinition> spells)
    {
        if (casting is null || newLevel < casting.FromLevel)
        {
            return null;
        }

        var levels = spells.ToDictionary(s => s.Index, s => s.Level, StringComparer.Ordinal);
        var own = character.Spells.Where(s => s.ClassIndex == definition.Index && !s.AlwaysPrepared).ToList();
        var slots = casting.SlotsAt(newLevel);
        return new LevelUpSpellcastingDto(
            definition.Index,
            definition.SpellcastingAbility ?? casting.Ability,
            casting.IsPact,
            casting.CantripsKnown.Count > 0 ? casting.CantripsKnownAt(newLevel) : classLevel?.CantripsKnown,
            casting.SpellsKnownAt(newLevel),
            SheetCalculator.MaxSpellLevel(slots),
            own.Count(s => levels.GetValueOrDefault(s.SpellIndex, -1) == 0),
            own.Count(s => levels.GetValueOrDefault(s.SpellIndex, -1) > 0),
            slots,
            false);
    }

    public static int ClassMaxSpellLevel(ClassDefinition definition, ClassLevel? classLevel) =>
        classLevel is not null && definition.Spellcasting?.MaxSpellLevelAt(classLevel.Level) is { } max ? max : MaxSpellLevel(classLevel);

    public static int MaxSpellLevel(ClassLevel? classLevel)
    {
        if (classLevel is null)
        {
            return 0;
        }

        for (var level = classLevel.SpellSlots.Count; level >= 1; level--)
        {
            if (classLevel.SpellSlots[level - 1] > 0)
            {
                return level;
            }
        }

        return 0;
    }
}

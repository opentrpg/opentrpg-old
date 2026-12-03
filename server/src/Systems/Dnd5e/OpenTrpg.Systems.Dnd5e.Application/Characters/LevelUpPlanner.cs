using OpenTrpg.Core.Application.Requirements;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed partial class LevelUpPlanner(ICatalogRepository catalog, ICharacterSheetService sheets, InvalidChoicesPlanner invalidChoices, IContentTextSource texts)
{
    private static readonly string[] FightingStyleAliasPrefixes = ["fighter-fighting-style-", "ranger-fighting-style-", "paladin-fighting-style-"];

    private const string FightingStylePrefix = "fighting-style-";

    private const int MaxWeaponOptions = 1000;

    public static string NormalizeIndex(string index)
    {
        var trimmed = index.Trim();
        foreach (var prefix in FightingStyleAliasPrefixes)
        {
            if (trimmed.StartsWith(prefix, StringComparison.Ordinal))
            {
                return FightingStylePrefix + trimmed[prefix.Length..];
            }
        }

        return trimmed;
    }

    public async Task<LevelUpPlan> BuildAsync(
        Dnd5eCharacter character,
        string? classIndex,
        IReadOnlySet<string> pendingPicks,
        CancellationToken cancellationToken = default,
        IReadOnlyDictionary<string, IReadOnlyList<string>>? pendingChoices = null)
    {
        ArgumentNullException.ThrowIfNull(character);
        ArgumentNullException.ThrowIfNull(pendingPicks);

        var allClasses = await catalog.ListClassesAsync(cancellationToken);
        var index = string.IsNullOrWhiteSpace(classIndex) ? character.OrderedClasses.FirstOrDefault()?.ClassIndex : classIndex.Trim();
        if (index is null)
        {
            throw AppException.Validation("classIndex", Strings.CharPlanClassRequired);
        }

        var definition = allClasses.FirstOrDefault(c => c.Index == index)
            ?? (character.Classes.Any(c => c.ClassIndex == index) ? await catalog.GetClassAsync(index, cancellationToken) : null)
            ?? throw AppException.Validation("classIndex", string.Format(Strings.CharSheetClassUnknown, index));
        var sheet = await sheets.CalculateAsync(character, cancellationToken);
        var entry = character.Classes.FirstOrDefault(c => c.ClassIndex == definition.Index);
        var newLevel = (entry?.Level ?? 0) + 1;
        if (newLevel > 20)
        {
            throw AppException.Validation("classIndex", Strings.CharClassAtMaxLevel);
        }

        var resolved = await texts.GetAsync(cancellationToken);
        var auxiliary = await PrerequisiteNames.LoadAsync(catalog, allClasses.Where(c => c.IsAuxiliary).Select(c => c.Prerequisites), [], cancellationToken);
        var classes = ClassOptions(character, sheet, allClasses, resolved, auxiliary.In(resolved));
        var classLevels = await catalog.ListClassLevelsAsync(definition.Index, cancellationToken);
        var classLevel = classLevels.FirstOrDefault(l => l.Level == newLevel);
        var subclasses = await catalog.ListSubclassesAsync(definition.Index, cancellationToken);
        var answered = character.Choices.Where(c => c.ClassIndex == definition.Index).Select(c => c.Key).ToHashSet(StringComparer.Ordinal);
        var allRules = WithKnownSpellCounts(await catalog.ListLevelChoiceRulesAsync(definition.Index, cancellationToken), definition, subclasses);
        var firstClass = entry is not null && character.OrderedClasses.FirstOrDefault()?.ClassIndex == entry.ClassIndex;
        var rules = SelectRules(allRules, entry?.SubclassIndex, newLevel, answered, firstClass);

        var classPicks = character.ActivePicks().Where(p => p.ClassIndex == definition.Index && p.SetId is not null).Select(p => p.Item.Index).Distinct(StringComparer.Ordinal).ToList();
        if (classPicks.Count > 0)
        {
            foreach (var picked in await catalog.ListOptionsByIndexAsync(classPicks, cancellationToken))
            {
                rules.AddRange(picked.LevelChoices.Where(r => r.Level == newLevel).Select(r => r.ToRule(picked.Index, definition.Index, null, newLevel)));
            }
        }
        if (entry is null && character.Classes.Count > 0)
        {
            rules.InsertRange(0, NewClassSpellRules(definition, classLevel, SheetCatalog.NameOf(definition, resolved)));
            if (MulticlassSkillRule(definition, SheetCatalog.NameOf(definition, resolved)) is { } multiclassSkill)
            {
                rules.Insert(0, multiclassSkill);
            }
        }

        rules = LevelChoiceOrder.Sort(rules);
        var (choices, spells) = await PlanChoicesAsync(
            new ChoicesInput(character, sheet, definition, entry?.SubclassIndex, newLevel, character.TotalLevel + 1, rules, classLevel, subclasses, allClasses, pendingPicks, pendingChoices),
            cancellationToken);

        var replacements = await invalidChoices.PlanAsync(character, sheet, cancellationToken);
        choices.AddRange(replacements.Select(r => r.Choice));

        return new LevelUpPlan
        {
            Character = character,
            Sheet = sheet,
            Class = definition,
            Entry = entry,
            NewClassLevel = newLevel,
            Classes = classes,
            AutomaticFeatures = await AutomaticFeaturesAsync(definition.Index, entry?.SubclassIndex, newLevel, classLevel, rules, subclasses, cancellationToken),
            Choices = choices,
            Spellcasting = SubclassSpellcasting(character, definition, SubclassCasting(definition, subclasses, entry?.SubclassIndex), classLevel, newLevel, spells)
                ?? Spellcasting(character, definition, classLevel, newLevel, spells),
            Replacements = replacements,
        };
    }
}

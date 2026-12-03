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
    private async Task<Dictionary<string, string>> PrerequisiteNamesAsync(
        IReadOnlyList<OptionPrerequisites> prerequisites,
        IReadOnlyList<OptionDefinition> options,
        IReadOnlyList<ClassDefinition> allClasses,
        CancellationToken cancellationToken)
    {
        var names = allClasses.ToDictionary(c => c.Index, c => c.Name, StringComparer.Ordinal);
        if (prerequisites.Count == 0)
        {
            return names;
        }

        var known = options.Select(o => o.Index).ToHashSet(StringComparer.Ordinal);
        var otherOptions = prerequisites.SelectMany(p => p.ReferencedOptions).Where(o => !known.Contains(o)).Distinct(StringComparer.Ordinal).ToList();
        if (otherOptions.Count > 0)
        {
            foreach (var option in await catalog.ListOptionsByIndexAsync(otherOptions, cancellationToken))
            {
                names[option.Index] = option.Name;
            }
        }

        var subclassIndexes = prerequisites.SelectMany(p => p.ReferencedSubclasses).Distinct(StringComparer.Ordinal).ToList();
        if (subclassIndexes.Count > 0)
        {
            foreach (var subclass in await catalog.ListSubclassesByIndexAsync(subclassIndexes, cancellationToken))
            {
                names[subclass.Index] = subclass.Name;
            }
        }

        return names;
    }

    private static SubclassSpellcasting? SubclassCasting(ClassDefinition definition, IReadOnlyList<SubclassDefinition> subclasses, string? subclass) =>
        definition.MayGainSubclassSpellcasting && subclass is not null
            ? subclasses.FirstOrDefault(s => s.Index == subclass)?.Spellcasting
            : null;

    private static List<LevelChoiceRule> WithKnownSpellCounts(IReadOnlyList<LevelChoiceRule> rules, ClassDefinition definition, IReadOnlyList<SubclassDefinition> subclasses) =>
        rules.Select(rule =>
        {
            if (rule.Choose > 0
                || rule.Kind is not (LevelChoiceKind.SpellsKnown or LevelChoiceKind.CantripsKnown)
                || SubclassCasting(definition, subclasses, rule.SubclassIndex) is not { } casting)
            {
                return rule;
            }

            var table = rule.Kind == LevelChoiceKind.SpellsKnown ? casting.SpellsKnown : casting.CantripsKnown;
            var increase = (Domain.Catalog.SubclassSpellcasting.At(table, rule.Level) ?? 0) - (Domain.Catalog.SubclassSpellcasting.At(table, rule.Level - 1) ?? 0);
            return increase > 0 ? AtLevel(rule, rule.Level, increase) : rule;
        }).ToList();

    public const string MulticlassSkillKey = "multiclass-skill";

    private static LevelChoiceRule? MulticlassSkillRule(ClassDefinition definition)
    {
        if (MulticlassRules.SkillsFor(definition.Multiclassing) is not { } skills)
        {
            return null;
        }

        string? from = null;
        if (skills.FromClassList)
        {
            using var document = System.Text.Json.JsonDocument.Parse(definition.SkillChoicesJson);
            if (document.RootElement.TryGetProperty("from", out var list) && list.ValueKind == System.Text.Json.JsonValueKind.Array && list.GetArrayLength() > 0)
            {
                from = list.GetRawText();
            }
        }

        return new LevelChoiceRule
        {
            Id = LevelChoiceRule.IdFor(definition.Index, null, 1, MulticlassSkillKey),
            ClassIndex = definition.Index,
            Level = 1,
            Key = MulticlassSkillKey,
            Name = Strings.CharPlanMulticlassSkillName,
            Kind = LevelChoiceKind.Skill,
            Choose = skills.Choose,
            FromJson = from,
            Note = skills.FromClassList
                ? string.Format(Strings.CharPlanMulticlassSkillFromList, BreakdownLabels.Class(definition.Index))
                : string.Format(Strings.CharPlanMulticlassSkillAny, BreakdownLabels.Class(definition.Index)),
        };
    }

    public const string CantripsKey = "cantrips";
    public const string SpellsKnownKey = "spells-known";
    public const string SpellbookKey = "spellbook";

    private static List<LevelChoiceRule> NewClassSpellRules(ClassDefinition definition, ClassLevel? level1)
    {
        var result = new List<LevelChoiceRule>();
        if (definition.SpellcastingAbility is null || level1 is null)
        {
            return result;
        }

        LevelChoiceRule Rule(string key, string name, LevelChoiceKind kind, int choose, string note, string filter) => new()
        {
            Id = LevelChoiceRule.IdFor(definition.Index, null, 1, key),
            ClassIndex = definition.Index,
            Level = 1,
            Key = key,
            Name = name,
            Kind = kind,
            Choose = choose,
            Note = note,
            FilterJson = filter,
        };

        if (level1.CantripsKnown is > 0 and var cantrips)
        {
            result.Add(Rule(
                CantripsKey,
                "Cantrips",
                LevelChoiceKind.CantripsKnown,
                cantrips,
                string.Format(Strings.CharPlanMulticlassCantrips, BreakdownLabels.Class(definition.Index)),
                $$"""{"spellList":"{{definition.Index}}","cantripsOnly":true}"""));
        }

        if (definition.SpellbookStartingSpells is { } startingSpells)
        {
            result.Add(Rule(
                SpellbookKey,
                "Spellbook",
                LevelChoiceKind.SpellbookSpells,
                startingSpells,
                string.Format(Strings.CharPlanStartingSpellbook, startingSpells, definition.Name),
                $$"""{"spellList":"{{definition.Index}}","maxSpellLevelBySlots":true}"""));
        }
        else if (level1.SpellsKnown is > 0 and var spells && MaxSpellLevel(level1) > 0)
        {
            result.Add(Rule(
                SpellsKnownKey,
                "Spells Known",
                LevelChoiceKind.SpellsKnown,
                spells,
                string.Format(Strings.CharPlanMulticlassSpellsKnown, BreakdownLabels.Class(definition.Index)),
                $$"""{"spellList":"{{definition.Index}}","maxSpellLevelBySlots":true}"""));
        }

        return result;
    }
}

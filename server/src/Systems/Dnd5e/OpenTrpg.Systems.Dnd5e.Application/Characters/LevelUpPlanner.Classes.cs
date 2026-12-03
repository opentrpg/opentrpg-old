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
    private static List<LevelUpClassDto> ClassOptions(Dnd5eCharacter character, CharacterSheet sheet, IReadOnlyList<ClassDefinition> allClasses, ContentTexts texts, Func<string, string?> prerequisiteName)
    {
        var names = allClasses.ToDictionary(c => c.Index, c => texts.Name(c.Source, c.LocalizedJson, c.Name), StringComparer.Ordinal);
        var labels = allClasses.ToDictionary(c => c.Index, c => SheetCatalog.NameOf(c, texts), StringComparer.Ordinal);
        string NameOf(string index) => names.GetValueOrDefault(index, index);
        string LabelOf(string index) => labels.GetValueOrDefault(index, index);
        int Score(string ability) => sheet.Abilities[ability].Score;
        var current = character.OrderedClasses;
        var result = new List<LevelUpClassDto>();
        foreach (var entry in current)
        {
            var definition = allClasses.FirstOrDefault(c => c.Index == entry.ClassIndex);
            var maxLevel = definition?.IsAuxiliary == true ? 1 : 20;
            result.Add(new LevelUpClassDto(
                entry.ClassIndex,
                definition is null ? entry.ClassIndex : NameOf(entry.ClassIndex),
                definition is not null && entry.Level < maxLevel,
                definition is null ? Strings.CharPlanClassNotInCatalog
                    : entry.Level < maxLevel ? null
                    : maxLevel == 1 ? Strings.CharPlanAuxiliaryOnce : Strings.CharClassAtMaxLevel,
                definition?.HitDie ?? 0,
                false,
                entry.Level,
                entry.SubclassIndex)
            {
                Auxiliary = definition?.IsAuxiliary == true,
                PrerequisitesText = definition is null ? null : texts.For(definition.Source, definition.LocalizedJson).NullableText("prerequisitesText", definition.PrerequisitesText),
            });
        }

        var picks = character.ActivePicks().Select(p => p.Item.Index).ToHashSet(StringComparer.Ordinal);
        foreach (var definition in allClasses.Where(c => current.All(e => e.ClassIndex != c.Index)))
        {
            var reason = definition.IsAuxiliary
                ? current.Count == 0
                    ? Strings.CharPlanAuxiliaryNotAtCreation
                    : PrerequisiteEvaluator.WhyNot(definition.Prerequisites, new PrerequisiteFacts
                    {
                        Character = character,
                        Sheet = sheet,
                        CharacterLevel = character.TotalLevel + 1,
                        ClassLevel = character.TotalLevel + 1,
                        Picks = picks,
                        IsPactClass = index => allClasses.FirstOrDefault(c => c.Index == index)?.IsPactCaster ?? false,
                        Name = i => prerequisiteName(i) ?? LabelOf(i),
                        Detailed = true,
                    })
                : current.Count == 0 ? null : MulticlassRules.WhyNot(definition.Index, current.Select(c => c.ClassIndex), Score, index => allClasses.FirstOrDefault(c => c.Index == index)?.Multiclassing, LabelOf);
            result.Add(new LevelUpClassDto(definition.Index, NameOf(definition.Index), reason is null, reason, definition.HitDie, true, 0, null)
            {
                Auxiliary = definition.IsAuxiliary,
                PrerequisitesText = texts.For(definition.Source, definition.LocalizedJson).NullableText("prerequisitesText", definition.PrerequisitesText),
            });
        }

        return result;
    }

    private static List<LevelChoiceRule> SelectRules(IReadOnlyList<LevelChoiceRule> all, string? subclass, int newLevel, IReadOnlySet<string> answered, bool firstClass)
    {
        var subclassRule = all.Where(r => r.Kind == LevelChoiceKind.Subclass && r.SubclassIndex is null).OrderBy(r => r.Level).FirstOrDefault();
        var choosingSubclass = subclass is null && subclassRule is not null && subclassRule.Level <= newLevel;

        var result = new List<LevelChoiceRule>();
        if (choosingSubclass)
        {
            result.Add(AtLevel(subclassRule!, newLevel, subclassRule!.Choose));
        }

        result.AddRange(all.Where(r =>
            r.Level == newLevel
            && r.Kind != LevelChoiceKind.Subclass
            && (r.SubclassIndex is null || r.SubclassIndex == subclass || (choosingSubclass && r.SubclassIndex is not null)))
            .OrderBy(r => r.SubclassIndex is null ? 0 : 1)
            .ThenBy(r => r.Kind == LevelChoiceKind.AsiOrFeat ? 0 : 1));

        var missed = all.Where(r =>
            r.SubclassIndex is not null
            && r.Kind != LevelChoiceKind.Subclass
            && r.Level < newLevel
            && (choosingSubclass ? r.Level >= subclassRule!.Level : r.SubclassIndex == subclass && !answered.Contains(r.Key)));
        var caughtUp = missed
            .GroupBy(r => (r.SubclassIndex, r.Key))
            .Where(g => result.All(r => r.SubclassIndex != g.Key.SubclassIndex || r.Key != g.Key.Key))
            .Select(g => g.OrderBy(r => r.Level).ToList())
            .Select(group => AtLevel(group[0], newLevel, group.Sum(r => r.Choose)));
        result.AddRange(caughtUp);

        if (firstClass && newLevel > 1)
        {
            foreach (var group in all.Where(r => IsInitialClassRule(r) && !answered.Contains(r.Key)).GroupBy(r => r.Key, StringComparer.Ordinal))
            {
                var missedChoose = group.Sum(r => r.Choose);
                var current = result.FindIndex(r => r.SubclassIndex is null && r.Key == group.Key);
                if (current >= 0)
                {
                    result[current] = AtLevel(result[current], newLevel, result[current].Choose + missedChoose);
                }
                else
                {
                    result.Add(AtLevel(group.First(), newLevel, missedChoose));
                }
            }
        }

        var replaceable = all
            .Where(r => r.Replace is not null && r.Level < newLevel && (r.SubclassIndex is null || r.SubclassIndex == subclass))
            .GroupBy(r => r.Key, StringComparer.Ordinal)
            .Where(g => result.All(r => r.Key != g.Key))
            .Select(g => g.MaxBy(r => r.Level)!)
            .Where(r => r.Replace?.AllowsAtLevelUp(newLevel, gainsNew: false) == true)
            .Select(r => AtLevel(r, newLevel, 0, note: string.Empty));
        result.AddRange(replaceable);
        return result;
    }

    private static LevelChoiceRule AtLevel(LevelChoiceRule rule, int level, int choose, string? note = null) => new()
    {
        Id = rule.Id,
        ClassIndex = rule.ClassIndex,
        SubclassIndex = rule.SubclassIndex,
        Level = level,
        Key = rule.Key,
        Name = rule.Name,
        LocalizedJson = rule.LocalizedJson,
        Kind = rule.Kind,
        SetId = rule.SetId,
        Choose = choose,
        FromJson = rule.FromJson,
        FilterJson = rule.FilterJson,
        ReplacePolicy = rule.ReplacePolicy,
        ReplaceLevelsJson = rule.ReplaceLevelsJson,
        ReplaceRest = rule.ReplaceRest,
        ReplaceCount = rule.ReplaceCount,
        Cumulative = rule.Cumulative,
        Note = note ?? rule.Note,
        After = rule.After,
        AlsoFromJson = rule.AlsoFromJson,
        Source = rule.Source,
    };
}

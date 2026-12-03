using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;
namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public static class MulticlassRules
{
    public const int MinimumScore = 13;

    private static readonly Dictionary<string, string[][]> Prerequisites = new(StringComparer.Ordinal)
    {
        ["barbarian"] = [[Abilities.Str]],
        ["bard"] = [[Abilities.Cha]],
        ["cleric"] = [[Abilities.Wis]],
        ["druid"] = [[Abilities.Wis]],
        ["fighter"] = [[Abilities.Str, Abilities.Dex]],
        ["monk"] = [[Abilities.Dex], [Abilities.Wis]],
        ["paladin"] = [[Abilities.Str], [Abilities.Cha]],
        ["ranger"] = [[Abilities.Dex], [Abilities.Wis]],
        ["rogue"] = [[Abilities.Dex]],
        ["sorcerer"] = [[Abilities.Cha]],
        ["warlock"] = [[Abilities.Cha]],
        ["wizard"] = [[Abilities.Int]],
    };

    private static readonly Dictionary<string, (ProficiencyType Type, string Key)[]> Proficiencies = new(StringComparer.Ordinal)
    {
        ["barbarian"] = [(ProficiencyType.Armor, "shields"), (ProficiencyType.Weapon, "simple-weapons"), (ProficiencyType.Weapon, "martial-weapons")],
        ["bard"] = [(ProficiencyType.Armor, "light-armor")],
        ["cleric"] = [(ProficiencyType.Armor, "light-armor"), (ProficiencyType.Armor, "medium-armor"), (ProficiencyType.Armor, "shields")],
        ["druid"] = [(ProficiencyType.Armor, "light-armor"), (ProficiencyType.Armor, "medium-armor"), (ProficiencyType.Armor, "shields")],
        ["fighter"] =
        [
            (ProficiencyType.Armor, "light-armor"), (ProficiencyType.Armor, "medium-armor"), (ProficiencyType.Armor, "shields"),
            (ProficiencyType.Weapon, "simple-weapons"), (ProficiencyType.Weapon, "martial-weapons"),
        ],
        ["monk"] = [(ProficiencyType.Weapon, "simple-weapons"), (ProficiencyType.Weapon, "shortswords")],
        ["paladin"] =
        [
            (ProficiencyType.Armor, "light-armor"), (ProficiencyType.Armor, "medium-armor"), (ProficiencyType.Armor, "shields"),
            (ProficiencyType.Weapon, "simple-weapons"), (ProficiencyType.Weapon, "martial-weapons"),
        ],
        ["ranger"] =
        [
            (ProficiencyType.Armor, "light-armor"), (ProficiencyType.Armor, "medium-armor"), (ProficiencyType.Armor, "shields"),
            (ProficiencyType.Weapon, "simple-weapons"), (ProficiencyType.Weapon, "martial-weapons"),
        ],
        ["rogue"] = [(ProficiencyType.Armor, "light-armor"), (ProficiencyType.Tool, "thieves-tools")],
        ["warlock"] = [(ProficiencyType.Armor, "light-armor"), (ProficiencyType.Weapon, "simple-weapons")],
    };

    public static string? Missing(string classIndex, Func<string, int> score, ClassMulticlassing? custom = null)
    {
        ArgumentNullException.ThrowIfNull(score);
        if (!Prerequisites.TryGetValue(classIndex, out var groups))
        {
            if (custom is null || (custom.Prerequisites.Count == 0 && custom.AnyOf.Count == 0))
            {
                return null;
            }

            var unmet = new List<string>();
            if (custom.AnyOf.Count > 0 && !custom.AnyOf.Any(group => group.All(p => score(p.Key) >= p.Value)))
            {
                unmet.Add(string.Join(Strings.SheetJoinOr, custom.AnyOf.Select(group => string.Join(Strings.SheetJoinAnd, group.Select(p => $"{BreakdownLabels.Ability(p.Key)} {p.Value}")))));
            }

            unmet.AddRange(custom.Prerequisites
                .Where(p => score(p.Key) < p.Value)
                .Select(p => $"{BreakdownLabels.Ability(p.Key)} {p.Value}"));
            return unmet.Count == 0 ? null : string.Join(Strings.SheetJoinAnd, unmet);
        }

        var missing = groups
            .Where(group => !group.Any(ability => score(ability) >= MinimumScore))
            .Select(group => string.Join(Strings.SheetJoinOr, group.Select(a => $"{BreakdownLabels.Ability(a)} {MinimumScore}")))
            .ToList();
        return missing.Count == 0 ? null : string.Join(Strings.SheetJoinAnd, missing);
    }

    public static string? WhyNot(string newClassIndex, IEnumerable<string> currentClassIndexes, Func<string, int> score, Func<string, ClassMulticlassing?>? custom = null)
    {
        ArgumentNullException.ThrowIfNull(currentClassIndexes);
        custom ??= _ => null;
        var reasons = new List<string>();
        if (Missing(newClassIndex, score, custom(newClassIndex)) is { } missingNew)
        {
            reasons.Add(string.Format(Strings.SheetMulticlassRequires, BreakdownLabels.Class(newClassIndex), missingNew));
        }

        foreach (var current in currentClassIndexes.Where(c => c != newClassIndex).Distinct(StringComparer.Ordinal))
        {
            if (Missing(current, score, custom(current)) is { } missingCurrent)
            {
                reasons.Add(string.Format(Strings.SheetMulticlassLeaveRequires, BreakdownLabels.Class(current), missingCurrent));
            }
        }

        return reasons.Count == 0 ? null : string.Join(" ", reasons);
    }

    public static IReadOnlyList<(ProficiencyType Type, string Key)> ProficienciesFor(string classIndex, ClassMulticlassing? custom = null) =>
        Proficiencies.TryGetValue(classIndex, out var list) ? list
        : custom is null ? []
        : [
            .. custom.Armor.Select(a => (ProficiencyType.Armor, ArmorKey(a))),
            .. custom.Weapons.Select(w => (ProficiencyType.Weapon, WeaponKey(w))),
            .. custom.Tools.Select(t => (ProficiencyType.Tool, t.Trim())),
        ];

    private static string ArmorKey(string key) => ProficiencyKeys.NormalizeArmor(key) ?? key.Trim().ToLowerInvariant();

    private static string WeaponKey(string key) => ProficiencyKeys.NormalizeWeapon(key);

    public static (int Choose, bool FromClassList)? SkillsFor(string classIndex, ClassMulticlassing? custom = null) => classIndex switch
    {
        "bard" => (1, false),
        "ranger" or "rogue" => (1, true),
        _ when custom is { Skills: > 0 } => (custom.Skills, true),
        _ => null,
    };
}

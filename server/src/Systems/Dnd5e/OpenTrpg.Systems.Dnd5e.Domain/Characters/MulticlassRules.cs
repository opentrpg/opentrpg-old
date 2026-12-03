using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;
namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public static class MulticlassRules
{
    public static string? Missing(ClassMulticlassing? multiclassing, Func<string, int> score)
    {
        ArgumentNullException.ThrowIfNull(score);
        if (multiclassing is null)
        {
            return null;
        }

        var unmet = new List<string>();
        if (multiclassing.AnyOf.Count > 0 && !multiclassing.AnyOf.Any(group => group.All(p => score(p.Key) >= p.Value)))
        {
            unmet.Add(string.Join(Strings.SheetJoinOr, multiclassing.AnyOf.Select(group => string.Join(Strings.SheetJoinAnd, group.Select(Requirement)))));
        }

        unmet.AddRange(multiclassing.Prerequisites.Where(p => score(p.Key) < p.Value).Select(Requirement));
        return unmet.Count == 0 ? null : string.Join(Strings.SheetJoinAnd, unmet);
    }

    private static string Requirement(KeyValuePair<string, int> prerequisite) => $"{BreakdownLabels.Ability(prerequisite.Key)} {prerequisite.Value}";

    public static string? WhyNot(
        string newClassIndex,
        IEnumerable<string> currentClassIndexes,
        Func<string, int> score,
        Func<string, ClassMulticlassing?> multiclassing,
        Func<string, string>? name = null)
    {
        name ??= index => BreakdownLabels.Class(index);
        ArgumentNullException.ThrowIfNull(currentClassIndexes);
        ArgumentNullException.ThrowIfNull(multiclassing);
        var reasons = new List<string>();
        if (Missing(multiclassing(newClassIndex), score) is { } missingNew)
        {
            reasons.Add(string.Format(Strings.SheetMulticlassRequires, name(newClassIndex), missingNew));
        }

        foreach (var current in currentClassIndexes.Where(c => c != newClassIndex).Distinct(StringComparer.Ordinal))
        {
            if (Missing(multiclassing(current), score) is { } missingCurrent)
            {
                reasons.Add(string.Format(Strings.SheetMulticlassLeaveRequires, name(current), missingCurrent));
            }
        }

        return reasons.Count == 0 ? null : string.Join(" ", reasons);
    }

    public static IReadOnlyList<(ProficiencyType Type, string Key)> ProficienciesFor(ClassMulticlassing? multiclassing) =>
        multiclassing is null ? []
        : [
            .. multiclassing.Armor.Select(a => (ProficiencyType.Armor, ArmorKey(a))),
            .. multiclassing.Weapons.Select(w => (ProficiencyType.Weapon, WeaponKey(w))),
            .. multiclassing.Tools.Select(t => (ProficiencyType.Tool, t.Trim())),
        ];

    private static string ArmorKey(string key) => ProficiencyKeys.NormalizeArmor(key) ?? key.Trim().ToLowerInvariant();

    private static string WeaponKey(string key) => ProficiencyKeys.NormalizeWeapon(key);

    public static (int Choose, bool FromClassList)? SkillsFor(ClassMulticlassing? multiclassing) =>
        multiclassing is { Skills: > 0 } ? (multiclassing.Skills, !multiclassing.SkillsFromAnySkill) : null;
}

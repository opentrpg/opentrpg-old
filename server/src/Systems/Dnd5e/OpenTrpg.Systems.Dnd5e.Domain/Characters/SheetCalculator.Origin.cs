using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Domain.Rules;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Rules;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public static partial class SheetCalculator
{
    private static (int Max, string? Label) AbilityCap(string ability, ChoiceEffects choices)
    {
        var cap = choices.Modifiers
            .Where(m => m.Kind == ItemModifierKind.AbilityMax && m.Target == ability && m.Condition is null && m.Formula is null && m.Value is >= AbilityRules.MinScore and <= AbilityRules.MaxScore)
            .OrderBy(m => m.Value)
            .FirstOrDefault();
        return cap is null ? (ImprovementMaxScore, null) : (cap.Value, cap.Label);
    }

    private static List<SourcedValue> LostSavingThrows(RaceInfo? race, SubraceInfo? subrace, ChoiceEffects choices)
    {
        var sources = new List<(string Source, string Label, IReadOnlyList<string> Lost)>();
        if (race?.Grants.RemoveSavingThrows is { } raceLost)
        {
            sources.Add((BreakdownSources.Race, race.Name.Length > 0 ? race.Name : BreakdownLabels.Race, raceLost.Fixed));
        }

        if (subrace?.Grants.RemoveSavingThrows is { } subraceLost)
        {
            sources.Add((BreakdownSources.Subrace, subrace.Name.Length > 0 ? subrace.Name : BreakdownLabels.Subrace, subraceLost.Fixed));
        }

        sources.AddRange(choices.Grants
            .Where(g => g.Grants.RemoveSavingThrows is not null)
            .Select(g => (g.Source, g.Label, g.RemovedSavingThrows.Count > 0 ? g.RemovedSavingThrows : g.Grants.RemoveSavingThrows!.Fixed)));

        var result = new List<SourcedValue>();
        foreach (var (source, label, lost) in sources)
        {
            foreach (var ability in lost.Where(a => Abilities.IsValid(a) && result.All(r => r.Value != a)))
            {
                result.Add(new SourcedValue(ability, source, label));
            }
        }

        return result;
    }

    private static List<SourcedValue> LostSkills(RaceInfo? race, SubraceInfo? subrace, ChoiceEffects choices)
    {
        var sources = new List<(string Source, string Label, IReadOnlyList<string> Lost)>();
        if (race?.Grants.RemoveSkills is { Count: > 0 } raceLost)
        {
            sources.Add((BreakdownSources.Race, race.Name.Length > 0 ? race.Name : BreakdownLabels.Race, raceLost));
        }

        if (subrace?.Grants.RemoveSkills is { Count: > 0 } subraceLost)
        {
            sources.Add((BreakdownSources.Subrace, subrace.Name.Length > 0 ? subrace.Name : BreakdownLabels.Subrace, subraceLost));
        }

        sources.AddRange(choices.Grants.Where(g => g.Grants.RemoveSkills.Count > 0).Select(g => (g.Source, g.Label, g.Grants.RemoveSkills)));

        var result = new List<SourcedValue>();
        foreach (var (source, label, lost) in sources)
        {
            foreach (var skill in lost.Where(s => result.All(r => r.Value != s)))
            {
                result.Add(new SourcedValue(skill, source, label));
            }
        }

        return result;
    }

    private static (string Size, string? Source) SizeOf(RaceInfo? race, SubraceInfo? subrace, ChoiceEffects choices)
    {
        var size = (race?.Size ?? string.Empty).Trim().ToLowerInvariant();
        string? source = race is null ? null : race.Name.Length > 0 ? race.Name : BreakdownLabels.Race;
        if (race?.Grants.Size is { } raceSize)
        {
            size = raceSize;
        }

        if (subrace?.Grants.Size is { } subraceSize)
        {
            (size, source) = (subraceSize, subrace.Name.Length > 0 ? subrace.Name : BreakdownLabels.Subrace);
        }

        foreach (var grant in choices.Grants.Where(g => g.Grants.Size is not null))
        {
            (size, source) = (grant.Grants.Size!, grant.Label);
        }

        return (size, source);
    }

    private sealed record DefenseLists(List<SourcedValue> Immunities, List<SourcedValue> ConditionImmunities, List<NaturalWeaponValue> NaturalWeapons);

    private static DefenseLists Defenses(RaceInfo? race, SubraceInfo? subrace, ChoiceEffects choices, List<ResistanceValue> resistances)
    {
        var sources = new List<(string Source, string Label, OptionGrants Grants)>();
        if (race is not null)
        {
            sources.Add((BreakdownSources.Race, race.Name.Length > 0 ? race.Name : BreakdownLabels.Race, race.Grants));
        }

        if (subrace is not null)
        {
            sources.Add((BreakdownSources.Subrace, subrace.Name.Length > 0 ? subrace.Name : BreakdownLabels.Subrace, subrace.Grants));
        }

        sources.AddRange(choices.Grants.Select(g => (g.Source, g.Label, g.Grants)));

        var lists = new DefenseLists([], [], []);
        foreach (var (source, label, grants) in sources)
        {
            foreach (var type in grants.Resistances.Where(t => resistances.All(r => r.DamageType != t)))
            {
                resistances.Add(new ResistanceValue(type, source, label));
            }

            foreach (var type in grants.Immunities.Where(t => lists.Immunities.All(r => r.Value != t)))
            {
                lists.Immunities.Add(new SourcedValue(type, source, label));
            }

            foreach (var condition in grants.ConditionImmunities.Where(t => lists.ConditionImmunities.All(r => r.Value != t)))
            {
                lists.ConditionImmunities.Add(new SourcedValue(condition, source, label));
            }

            lists.NaturalWeapons.AddRange(grants.NaturalWeapons.Select(w => new NaturalWeaponValue(w, label)));
        }

        foreach (var chosen in choices.ChosenResistances.Where(c => resistances.All(r => r.DamageType != c.DamageType)))
        {
            resistances.Add(new ResistanceValue(chosen.DamageType, BreakdownSources.Feature, chosen.Label));
        }

        return lists;
    }
}

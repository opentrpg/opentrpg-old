using System.Globalization;
using System.Text.Json;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed record OptionResource(string Key, string Name, string Max, RechargeKind Recharge)
{
    public RollOnRest? RollOnRest { get; init; }

    public IReadOnlyDictionary<int, int>? MaxByLevel { get; init; }

    public int Min { get; init; } = 1;

    public int? Die { get; init; }

    public IReadOnlyDictionary<int, int>? DieByLevel { get; init; }

    public bool AddsFormulaToTable { get; init; }

    public RechargeRoll? RechargeRoll { get; init; }

    public IReadOnlyDictionary<int, RechargeKind>? RechargeByLevel { get; init; }

    public string? RechargeText { get; init; }

    public ResourceTiming Timing { get; init; }

    public IReadOnlyList<ResourceAllowance> Allows { get; init; } = [];

    public RechargeKind RechargeAt(int classLevel) =>
        RechargeByLevel?.Where(e => e.Key <= classLevel).OrderByDescending(e => e.Key).Select(e => (RechargeKind?)e.Value).FirstOrDefault() ?? Recharge;

    public const string ProficiencyBonusFormula = ResourceFormula.ProficiencyBonus;
    public const string ClassLevelFormula = ResourceFormula.ClassLevel;
    public const string HalfClassLevelFormula = ResourceFormula.HalfClassLevel;
    public const string ModifierFormulaPrefix = ResourceFormula.ModifierPrefix;

    public static bool IsValidMax(string max, int min = 1)
    {
        var terms = ResourceFormula.Parse(max);
        if (terms is null)
        {
            return false;
        }

        if (terms.Any(t => t.Symbol is not null))
        {
            return true;
        }

        var total = terms.Sum(t => t.Factor);
        return total >= Math.Clamp(min, 0, 1) && total <= CharacterResource.MaxUses;
    }

    public int Evaluate(int proficiencyBonus, int classLevel, Func<string, int> abilityModifier) =>
        Calculate(proficiencyBonus, classLevel, abilityModifier)?.Total ?? 0;

    public ValueBreakdown? Calculate(int proficiencyBonus, int classLevel, Func<string, int> abilityModifier, string? label = null)
    {
        ArgumentNullException.ThrowIfNull(abilityModifier);
        label ??= Name;
        var builder = new BreakdownBuilder();
        if (MaxByLevel is { Count: > 0 } table)
        {
            var entry = AtLevel(table, classLevel);
            if (entry is null && !AddsFormulaToTable)
            {
                return null;
            }

            if (entry is { } found)
            {
                builder.Add(BreakdownSources.Feature, BreakdownLabels.ByLevel(label, found.Level), found.Value);
            }

            if (!AddsFormulaToTable)
            {
                return builder.Clamp(0, CharacterResource.MaxUses, BreakdownLabels.UsesLimit).Build();
            }
        }

        if (ResourceFormula.Parse(Max) is { } terms)
        {
            ResourceFormula.AddTerms(builder, terms, proficiencyBonus, classLevel, abilityModifier, label);
        }
        else if (!AddsFormulaToTable)
        {
            builder.Add(BreakdownSources.Feature, label, int.TryParse(Max, NumberStyles.AllowLeadingSign, CultureInfo.InvariantCulture, out var number) ? number : 1);
        }

        var min = Math.Clamp(Min, 0, CharacterResource.MaxUses);
        if (builder.Total < min)
        {
            builder.SetTo(BreakdownSources.Base, BreakdownLabels.MinimumOf(min), min);
        }

        return builder.Clamp(min, CharacterResource.MaxUses, BreakdownLabels.UsesLimit).Build();
    }

    public string? DiceAt(int classLevel) =>
        (DieByLevel is { Count: > 0 } table && AtLevel(table, classLevel) is { } entry ? entry.Value : Die) is { } die ? $"d{die}" : null;

    private static (int Level, int Value)? AtLevel(IReadOnlyDictionary<int, int> table, int classLevel)
    {
        var levels = table.Keys.Where(l => l <= classLevel).ToList();
        return levels.Count == 0 ? null : (levels.Max(), table[levels.Max()]);
    }
}

public sealed record RechargeRoll(int Die, int Min)
{
    public string Dice => $"d{Die}";
}

public sealed record OptionCost(string Resource, int Amount)
{
    public const int MinAmount = 1;
    public const int MaxAmount = 20;
}

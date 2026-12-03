using System.Text.Json.Nodes;
using System.Globalization;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog.Formulas;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed record OptionResource(string Key, string Name, string Max, RechargeKind Recharge)
{
    public RollOnRest? RollOnRest { get; init; }

    public ScaledTable<int>? MaxByLevel { get; init; }

    public int Min { get; init; } = 1;

    public string? Dice { get; init; }

    public ScaledTable<string>? DiceByLevel { get; init; }

    public bool AddsFormulaToTable { get; init; }

    public RechargeRoll? RechargeRoll { get; init; }

    public ScaledTable<RechargeKind>? RechargeByLevel { get; init; }

    public string? RechargeText { get; init; }

    public ResourceTiming Timing { get; init; }

    public IReadOnlyList<ResourceAllowance> Allows { get; init; } = [];

    public string? Regain { get; init; }

    public string? SpendMax { get; init; }

    public ResourceOnMiss OnMiss { get; init; }

    public bool PlayerRestore { get; init; }

    public JsonObject? Localized { get; init; }

    public string? TextSource { get; init; }

    public RechargeKind RechargeAt(IFormulaVariables variables) =>
        RechargeByLevel?.At(variables, ScaleVariables.ClassLevel)?.Value ?? Recharge;

    public static bool IsValidMax(string max, int min = 1)
    {
        if (ResourceFormulas.Parse(max) is not { } formula || ResourceFormulas.HasDice(formula))
        {
            return false;
        }

        return ResourceFormulas.Constant(formula) is not { } total
            || (total >= Math.Clamp(min, 0, 1) && total <= CharacterResource.MaxUses);
    }

    public ValueBreakdown? Calculate(IFormulaVariables variables, string? label = null)
    {
        ArgumentNullException.ThrowIfNull(variables);
        label ??= Name;
        var builder = new BreakdownBuilder();
        if (MaxByLevel is { Entries.Count: > 0 } table)
        {
            var entry = table.At(variables, ScaleVariables.ClassLevel);
            if (entry is null && !AddsFormulaToTable)
            {
                return null;
            }

            if (entry is { } found)
            {
                builder.Add(
                    BreakdownSources.Feature,
                    table.Scale is null ? BreakdownLabels.ByLevel(label, found.Key) : $"{label}: {table.Label(found.Variable, ScaleVariables.ClassLevel)}",
                    found.Value);
            }

            if (!AddsFormulaToTable)
            {
                return builder.Clamp(0, CharacterResource.MaxUses, BreakdownLabels.UsesLimit).Build();
            }
        }

        if (ResourceFormulas.Parse(Max) is { } formula)
        {
            ResourceFormulas.AddTerms(builder, formula, variables, label);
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

    public DiceBreakdown? DiceAt(IFormulaVariables variables, string? label = null)
    {
        ArgumentNullException.ThrowIfNull(variables);
        var entry = DiceByLevel?.At(variables, ScaleVariables.ClassLevel);
        var text = entry?.Value ?? Dice;
        if (ResourceFormulas.Parse(text) is not { } formula)
        {
            return null;
        }

        var value = formula.Evaluate(variables);
        var partLabel = entry is { } found ? DiceByLevel!.Label(found.Variable, ScaleVariables.ClassLevel) : label ?? Name;
        return new DiceBreakdown(value.Text, ResourceFormulas.DiceParts(formula, value, partLabel));
    }

    public string? RegainAt(IFormulaVariables variables) => ResourceRegain.Evaluate(Regain, variables);

    public ResourceSpend? SpendAt(IFormulaVariables variables) =>
        ResourceFormulas.Parse(SpendMax) is { } formula
            ? new ResourceSpend(Math.Clamp(formula.Evaluate(variables).Max, 1, CharacterResource.MaxUses), OnMiss)
            : null;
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

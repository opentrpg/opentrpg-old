using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed record SenseValue(string Sense, int Feet, string BreakdownKey);

public sealed record SheetTriggerEffect(TriggerEffectKind Kind, string Text, string? Dice)
{
    public string? Table { get; init; }

    public string? Expr { get; init; }

    public int? Min { get; init; }

    public int? Max { get; init; }

    public string? CompareOp { get; init; }

    public int? CompareValue { get; init; }

    public string? Resource { get; init; }

    public int? Amount { get; init; }
}

public sealed record SheetTrigger(
    string Source,
    string WhenText,
    int? NaturalMax,
    TargetRollKind? Roll,
    TargetRollAgainst? Against,
    IReadOnlyList<SheetTriggerEffect> Effects)
{
    public string Event { get; init; } = ConditionAtoms.TargetRollKey;

    public int? MinSlotLevel { get; init; }
}

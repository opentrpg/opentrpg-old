using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed record SenseValue(string Sense, int Feet, string BreakdownKey);

public sealed record SheetTriggerEffect(TriggerEffectKind Kind, string Text, string? Dice);

public sealed record SheetTrigger(
    string Source,
    string WhenText,
    int? NaturalMax,
    TargetRollKind Roll,
    TargetRollAgainst Against,
    IReadOnlyList<SheetTriggerEffect> Effects);

using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed record SheetCounterThreshold(int At, int? Until, string? Label, bool Active);

public sealed record SheetCounter(
    string Key,
    string Name,
    int Value,
    int? Max,
    IReadOnlyList<CounterEventKind> Sources,
    CounterReset Reset,
    IReadOnlyList<SheetCounterThreshold> Thresholds)
{
    public int Cap => Max ?? CounterRule.MaxValue;
}

namespace OpenTrpg.Systems.Dnd5e.Domain.Rules;

public sealed class NpcNameTable
{
    public const int MaxEntries = 100;
    public const int EntryMaxLength = 40;

    public required string Index { get; init; }

    public IReadOnlyList<string> Races { get; init; } = [];

    public IReadOnlyList<string> Starts { get; init; } = [];

    public IReadOnlyList<string> Middles { get; init; } = [];

    public IReadOnlyList<string> Ends { get; init; } = [];

    public IReadOnlyList<string> Families { get; init; } = [];

    public required string Source { get; init; }

    public string? ProvenanceJson { get; init; }
}

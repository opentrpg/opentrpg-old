namespace OpenTrpg.Core.Domain.Characters;

public sealed record CharacterProfileEdit
{
    public string? Name { get; init; }

    public string? Notes { get; init; }

    public string? Backstory { get; init; }

    public int? Money { get; init; }}

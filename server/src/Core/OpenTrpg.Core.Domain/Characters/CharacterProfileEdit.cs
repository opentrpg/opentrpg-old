namespace OpenTrpg.Core.Domain.Characters;

public sealed record CharacterProfileEdit
{
    public string? Name { get; init; }

    public string? Notes { get; init; }

    public string? Backstory { get; init; }

    public string? PersonalityTraits { get; init; }

    public string? Ideals { get; init; }

    public string? Bonds { get; init; }

    public string? Flaws { get; init; }

    public int? Money { get; init; }

    public int? HeightInches { get; init; }

    public int? WeightPounds { get; init; }
}

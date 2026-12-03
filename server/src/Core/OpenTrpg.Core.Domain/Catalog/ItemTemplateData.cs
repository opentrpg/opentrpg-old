namespace OpenTrpg.Core.Domain.Catalog;

public sealed record ItemTemplateData
{
    public required string Name { get; init; }

    public ItemCategory Category { get; init; }

    public string Subcategory { get; init; } = string.Empty;

    public int? Cost { get; init; }

    public decimal? WeightLb { get; init; }

    public IReadOnlyList<string> Description { get; init; } = [];

    public string SystemJson { get; init; } = "{}";

    public string SystemTags { get; init; } = string.Empty;

    public string? LocalizedNamesJson { get; init; }
}

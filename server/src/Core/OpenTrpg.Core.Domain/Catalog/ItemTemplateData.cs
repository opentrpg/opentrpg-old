namespace OpenTrpg.Core.Domain.Catalog;

public sealed record ItemTemplateData
{
    public required string Name { get; init; }

    public required string Category { get; init; }

    public string Subcategory { get; init; } = string.Empty;

    public int? Cost { get; init; }

    public decimal? Weight { get; init; }

    public IReadOnlyList<string> Description { get; init; } = [];

    public string SystemJson { get; init; } = "{}";

    public string SystemTags { get; init; } = string.Empty;

    public string LocalizedJson { get; init; } = LocalizedText.Empty;

    public string? ProvenanceJson { get; init; }
}

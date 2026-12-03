namespace OpenTrpg.Core.Domain.Catalog;

public sealed class CatalogTranslation
{
    public const int ElementTypeMaxLength = 40;

    public const int ElementIndexMaxLength = 100;

    public required string Source { get; init; }

    public required string Language { get; init; }

    public required string TargetSource { get; init; }

    public required string ElementType { get; init; }

    public required string ElementIndex { get; init; }

    public string Json { get; init; } = "{}";
}

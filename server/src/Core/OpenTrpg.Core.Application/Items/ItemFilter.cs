using OpenTrpg.Core.Domain.Catalog;

namespace OpenTrpg.Core.Application.Items;

public sealed record ItemFilter(string? Search, ItemCategory? Category)
{
    public IReadOnlyList<ItemCategory>? Categories { get; init; }

    public string? SubcategoryPrefix { get; init; }

    public IReadOnlyList<string>? Tags { get; init; }

    public string? Tag { get; init; }

    public bool TagOrSubcategory { get; init; }

    public IReadOnlyList<string>? Indexes { get; init; }

    public IReadOnlyList<string>? SearchIndexes { get; init; }

    public const int LocalizedSearchMinLength = 3;

    public ItemSort Sort { get; init; } = ItemSort.Name;
}

public enum ItemSort
{
    Name,

    Price,

    PriceDescending,
}

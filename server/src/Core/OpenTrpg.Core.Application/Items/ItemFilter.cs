using OpenTrpg.Core.Domain.Catalog;

namespace OpenTrpg.Core.Application.Items;

public sealed record ItemFilter(string? Search, ItemCategory? Category, ItemRarity? Rarity)
{
    public IReadOnlyList<ItemCategory>? Categories { get; init; }

    public string? SubcategoryPrefix { get; init; }

    public string? Property { get; init; }

    public bool PropertyOrSubcategory { get; init; }

    public IReadOnlyList<string>? Indexes { get; init; }

    public IReadOnlyList<string>? SearchIndexes { get; init; }

    public const int LocalizedSearchMinLength = 3;

    public bool MagicOnly { get; init; }

    public ItemSort Sort { get; init; } = ItemSort.Name;
}

public enum ItemSort
{
    Name,

    Price,

    PriceDescending,
}

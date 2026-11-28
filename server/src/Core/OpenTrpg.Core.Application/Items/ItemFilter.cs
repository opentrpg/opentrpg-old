using OpenTrpg.Core.Domain.Catalog;

namespace OpenTrpg.Core.Application.Items;

/// <param name="Search">Lower-case term matched against the name; null for no search.</param>
public sealed record ItemFilter(string? Search, ItemCategory? Category, ItemRarity? Rarity)
{
    /// <summary>Any of these categories (on top of <see cref="Category"/>); null for every category.</summary>
    public IReadOnlyList<ItemCategory>? Categories { get; init; }

    /// <summary>Lower-case prefix of the subcategory ("simple" matches "Simple Melee"); null for any.</summary>
    public string? SubcategoryPrefix { get; init; }

    /// <summary>Only items with this property ("firearm", case-insensitive); null for any.</summary>
    public string? Property { get; init; }

    /// <summary>
    /// With both <see cref="Property"/> and <see cref="SubcategoryPrefix"/>: items matching either of them (exotic
    /// weapons by subcategory, exotic armor by property) instead of both.
    /// </summary>
    public bool PropertyOrSubcategory { get; init; }

    /// <summary>Only catalog items with one of these dataset indexes; null for any.</summary>
    public IReadOnlyList<string>? Indexes { get; init; }

    /// <summary>
    /// With <see cref="Search"/>: catalog items with one of these indexes match too (the app sends the glossary matches
    /// of a search in Spanish, ADR 0013: "espada larga" → <c>longsword</c>); null for none.
    /// </summary>
    public IReadOnlyList<string>? SearchIndexes { get; init; }

    /// <summary>
    /// Shortest search also matched against the localized names (shorter terms would hit the language codes of their
    /// JSON).
    /// </summary>
    public const int LocalizedSearchMinLength = 3;

    /// <summary>Only magic items: those with a rarity, whatever their category (a +1 weapon, a potion).</summary>
    public bool MagicOnly { get; init; }

    /// <summary>The order of the results: by name (default) or by price.</summary>
    public ItemSort Sort { get; init; } = ItemSort.Name;
}

/// <summary>The order of an item search.</summary>
public enum ItemSort
{
    /// <summary>By name, A to Z.</summary>
    Name,

    /// <summary>Cheapest first; items without a price last.</summary>
    Price,

    /// <summary>Most expensive first; items without a price last.</summary>
    PriceDescending,
}

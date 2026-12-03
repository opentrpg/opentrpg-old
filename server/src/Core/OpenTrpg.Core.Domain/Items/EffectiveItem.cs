using System.Text.Json.Nodes;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Resources;

namespace OpenTrpg.Core.Domain.Items;

public sealed record EffectiveItem
{
    public static string UnnamedItem => Strings.UnnamedItem;

    private static readonly string[] ConsumableSubcategories = ["Potion", "Scroll", "Ammunition"];

    public required string Name { get; init; }

    public ItemCategory Category { get; init; }

    public string? Subcategory { get; init; }

    public decimal? WeightLb { get; init; }

    public IReadOnlyList<string> Description { get; init; } = [];

    public JsonObject System { get; init; } = [];

    public bool IsCustom { get; init; }

    public bool IsConsumable => Category == ItemCategory.Consumable
        || (Subcategory is { } sub && ConsumableSubcategories.Contains(sub, StringComparer.OrdinalIgnoreCase));

    public bool IsStackable => IsConsumable || Category == ItemCategory.AdventuringGear;

    public static EffectiveItem Resolve(ItemTemplate? template, ItemOverrides overrides)
    {
        ArgumentNullException.ThrowIfNull(overrides);

        return new EffectiveItem
        {
            Name = overrides.Name ?? template?.Name ?? UnnamedItem,
            Category = overrides.Category ?? template?.Category ?? ItemCategory.Other,
            Subcategory = string.IsNullOrEmpty(template?.Subcategory) ? null : template.Subcategory,
            WeightLb = overrides.WeightLb ?? template?.WeightLb,
            Description = overrides.Description ?? template?.Description ?? [],
            System = SystemData.Merge(SystemData.Parse(template?.SystemJson), SystemData.Parse(overrides.SystemJson)),
            IsCustom = template is null || !overrides.IsEmpty,
        };
    }
}

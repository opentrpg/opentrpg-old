using System.Text.Json.Nodes;
using System.Text.Json.Serialization;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;

namespace OpenTrpg.Core.Application.Items;

public sealed record ItemOverridesDto
{
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public string? Name { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public IReadOnlyList<string>? Description { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public string? Category { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public decimal? Weight { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public JsonObject? System { get; init; }

    public static ItemOverridesDto From(ItemOverrides o, IItemSystem items)
    {
        ArgumentNullException.ThrowIfNull(o);
        ArgumentNullException.ThrowIfNull(items);
        return new()
        {
            Name = o.Name,
            Description = o.Description,
            Category = o.Category,
            Weight = o.Weight,
            System = items.DescribeOverrides(o.SystemJson),
        };
    }

    public ItemOverrides ToDomain(IItemSystem items)
    {
        ArgumentNullException.ThrowIfNull(items);
        return new()
        {
            Name = Name,
            Description = Description,
            Category = Category is null ? null : ItemRules.CheckedCategory(items, Category),
            Weight = Weight,
            SystemJson = items.NormalizeOverrides(System),
        };
    }

    public ItemOverridesDto WithoutNullSystemValues() =>
        System is null ? this : this with { System = SystemData.WithoutNulls(System) };
}

public sealed record EffectiveItemDto(
    string Name,
    string Category,
    string? Subcategory,
    decimal? Weight,
    IReadOnlyList<string> Description,
    JsonObject System)
{
    public static EffectiveItemDto From(EffectiveItem e, IItemSystem items)
    {
        ArgumentNullException.ThrowIfNull(e);
        ArgumentNullException.ThrowIfNull(items);
        return new(e.Name, e.Category ?? items.FallbackCategory, e.Subcategory, e.Weight, e.Description, items.DescribeEffective(new ItemRef(e)));
    }
}

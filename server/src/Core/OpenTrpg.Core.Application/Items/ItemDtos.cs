using System.Text.Json.Serialization;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;

namespace OpenTrpg.Core.Application.Items;

public sealed record ItemModifierDto(string Kind, string? Target, int Value)
{
    public static ItemModifierDto From(ItemModifier m) => new(m.Kind.ToString(), m.Target, m.Value);

    public static IReadOnlyList<ItemModifierDto> FromAll(IEnumerable<ItemModifier> modifiers) => modifiers.Select(From).ToList();

    public ItemModifier ToDomain() => new(EnumNames.Parse<ItemModifierKind>(Kind), Target, Value);
}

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
    public ItemSystemOverridesDto? System { get; init; }

    public static ItemOverridesDto From(ItemOverrides o) => new()
    {
        Name = o.Name,
        Description = o.Description,
        Category = o.Category?.ToString(),
        Weight = o.WeightLb,
        System = ItemSystemOverridesDto.From(o),
    };

    public ItemOverrides ToDomain() => new()
    {
        Name = Name,
        Description = Description,
        Category = Category is null ? null : EnumNames.Parse<ItemCategory>(Category),
        DamageDice = System?.Damage?.Dice,
        DamageType = System?.Damage?.Type,
        VersatileDice = System?.Damage?.Versatile,
        Properties = System?.Properties,
        RangeNormal = System?.Range?.Normal,
        RangeLong = System?.Range?.Long,
        ArmorClassBase = System?.Armor?.Base,
        AddDexModifier = System?.Armor?.AddDex,
        MaxDexBonus = System?.Armor?.MaxDex,
        StrengthMinimum = System?.Armor?.StrengthMinimum,
        StealthDisadvantage = System?.Armor?.StealthDisadvantage,
        WeightLb = Weight,
        Rarity = System?.Rarity is { } rarity ? EnumNames.Parse<ItemRarity>(rarity) : null,
        RequiresAttunement = System?.RequiresAttunement,
        AttackBonus = System?.AttackBonus,
        DamageBonus = System?.DamageBonus,
        Effects = System?.Effects,
        Modifiers = System?.Modifiers?.Select(m => m.ToDomain()).ToArray(),
    };
}

public sealed record EffectiveItemDto(
    string Name,
    string Category,
    string? Subcategory,
    decimal? Weight,
    IReadOnlyList<string> Description,
    EffectiveItemSystemDto System)
{
    public static EffectiveItemDto From(EffectiveItem e) => new(
        e.Name,
        e.Category.ToString(),
        e.Subcategory,
        e.WeightLb,
        e.Description,
        EffectiveItemSystemDto.From(e));
}

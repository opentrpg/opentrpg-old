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
    public string? DamageDice { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public string? DamageType { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public string? VersatileDice { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public IReadOnlyList<string>? Properties { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public int? RangeNormal { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public int? RangeLong { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public int? ArmorClassBase { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public bool? AddDexModifier { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public int? MaxDexBonus { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public int? StrengthMinimum { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public bool? StealthDisadvantage { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public decimal? WeightLb { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public string? Rarity { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public bool? RequiresAttunement { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public int? AttackBonus { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public int? DamageBonus { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public IReadOnlyList<string>? Effects { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public IReadOnlyList<ItemModifierDto>? Modifiers { get; init; }

    public static ItemOverridesDto From(ItemOverrides o) => new()
    {
        Name = o.Name,
        Description = o.Description,
        Category = o.Category?.ToString(),
        DamageDice = o.DamageDice,
        DamageType = o.DamageType,
        VersatileDice = o.VersatileDice,
        Properties = o.Properties,
        RangeNormal = o.RangeNormal,
        RangeLong = o.RangeLong,
        ArmorClassBase = o.ArmorClassBase,
        AddDexModifier = o.AddDexModifier,
        MaxDexBonus = o.MaxDexBonus,
        StrengthMinimum = o.StrengthMinimum,
        StealthDisadvantage = o.StealthDisadvantage,
        WeightLb = o.WeightLb,
        Rarity = o.Rarity?.ToString(),
        RequiresAttunement = o.RequiresAttunement,
        AttackBonus = o.AttackBonus,
        DamageBonus = o.DamageBonus,
        Effects = o.Effects,
        Modifiers = o.Modifiers is null ? null : ItemModifierDto.FromAll(o.Modifiers),
    };

    public ItemOverrides ToDomain() => new()
    {
        Name = Name,
        Description = Description,
        Category = Category is null ? null : EnumNames.Parse<ItemCategory>(Category),
        DamageDice = DamageDice,
        DamageType = DamageType,
        VersatileDice = VersatileDice,
        Properties = Properties,
        RangeNormal = RangeNormal,
        RangeLong = RangeLong,
        ArmorClassBase = ArmorClassBase,
        AddDexModifier = AddDexModifier,
        MaxDexBonus = MaxDexBonus,
        StrengthMinimum = StrengthMinimum,
        StealthDisadvantage = StealthDisadvantage,
        WeightLb = WeightLb,
        Rarity = Rarity is null ? null : EnumNames.Parse<ItemRarity>(Rarity),
        RequiresAttunement = RequiresAttunement,
        AttackBonus = AttackBonus,
        DamageBonus = DamageBonus,
        Effects = Effects,
        Modifiers = Modifiers?.Select(m => m.ToDomain()).ToArray(),
    };
}

public sealed record DamageDto(string Dice, string? Type, string? Versatile);

public sealed record RangeDto(int Normal, int? Long);

public sealed record ArmorDto(int Base, bool AddDex, int? MaxDex, int? StrengthMinimum, bool StealthDisadvantage);

public sealed record EffectiveItemDto(
    string Name,
    string Category,
    string? Subcategory,
    string? Rarity,
    bool RequiresAttunement,
    decimal? WeightLb,
    DamageDto? Damage,
    IReadOnlyList<string> Properties,
    RangeDto? Range,
    ArmorDto? Armor,
    int AttackBonus,
    int DamageBonus,
    IReadOnlyList<string> Effects,
    IReadOnlyList<string> Description,
    IReadOnlyList<ItemModifierDto> Modifiers)
{
    public static EffectiveItemDto From(EffectiveItem e) => new(
        e.Name,
        e.Category.ToString(),
        e.Subcategory,
        e.Rarity?.ToString(),
        e.RequiresAttunement,
        e.WeightLb,
        e.DamageDice is { } dice ? new DamageDto(dice, e.DamageType, e.VersatileDice) : null,
        e.Properties,
        e.RangeNormal is { } normal ? new RangeDto(normal, e.RangeLong) : null,
        e.ArmorClassBase is { } armorBase ? new ArmorDto(armorBase, e.AddDexModifier, e.MaxDexBonus, e.StrengthMinimum, e.StealthDisadvantage) : null,
        e.AttackBonus,
        e.DamageBonus,
        e.Effects,
        e.Description,
        ItemModifierDto.FromAll(e.Modifiers));
}

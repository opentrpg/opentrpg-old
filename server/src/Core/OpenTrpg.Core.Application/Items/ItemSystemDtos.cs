using System.Text.Json;
using System.Text.Json.Serialization;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;

namespace OpenTrpg.Core.Application.Items;

public sealed record DamageDto(string Dice, string? Type, string? Versatile);

public sealed record RangeDto(int Normal, int? Long);

public sealed record ArmorDto(int Base, bool AddDex, int? MaxDex, int? StrengthMinimum, bool StealthDisadvantage);

public sealed record ItemSystemDto
{
    public string? Rarity { get; init; }

    public bool RequiresAttunement { get; init; }

    public DamageDto? Damage { get; init; }

    public IReadOnlyList<string>? Properties { get; init; }

    public RangeDto? Range { get; init; }

    public ArmorDto? Armor { get; init; }

    public IReadOnlyList<string>? Effects { get; init; }

    public IReadOnlyList<ItemModifierDto>? Modifiers { get; init; }

    [JsonExtensionData]
    public Dictionary<string, JsonElement>? Extra { get; init; }

    public static ItemSystemDto From(ItemTemplateData d, string? systemDataJson = null)
    {
        ArgumentNullException.ThrowIfNull(d);
        return new ItemSystemDto
        {
            Rarity = d.Rarity?.ToString(),
            RequiresAttunement = d.RequiresAttunement,
            Damage = d.DamageDice is { } dice ? new DamageDto(dice, d.DamageType, d.VersatileDice) : null,
            Properties = d.Properties,
            Range = d.RangeNormal is { } normal ? new RangeDto(normal, d.RangeLong) : null,
            Armor = d.ArmorClassBase is { } armor ? new ArmorDto(armor, d.AddDexModifier ?? false, d.MaxDexBonus, d.StrengthMinimum, d.StealthDisadvantage) : null,
            Effects = d.Effects,
            Modifiers = ItemModifierDto.FromAll(d.Modifiers),
            Extra = systemDataJson is null ? null : JsonSerializer.Deserialize<Dictionary<string, JsonElement>>(systemDataJson),
        };
    }
}

public sealed record ItemSummarySystemDto(string? Rarity, bool RequiresAttunement);

public sealed record EffectiveItemSystemDto(
    string? Rarity,
    bool RequiresAttunement,
    DamageDto? Damage,
    IReadOnlyList<string> Properties,
    RangeDto? Range,
    ArmorDto? Armor,
    int AttackBonus,
    int DamageBonus,
    IReadOnlyList<string> Effects,
    IReadOnlyList<ItemModifierDto> Modifiers)
{
    public static EffectiveItemSystemDto From(EffectiveItem e)
    {
        ArgumentNullException.ThrowIfNull(e);
        return new(
            e.Rarity?.ToString(),
            e.RequiresAttunement,
            e.DamageDice is { } dice ? new DamageDto(dice, e.DamageType, e.VersatileDice) : null,
            e.Properties,
            e.RangeNormal is { } normal ? new RangeDto(normal, e.RangeLong) : null,
            e.ArmorClassBase is { } armorBase ? new ArmorDto(armorBase, e.AddDexModifier, e.MaxDexBonus, e.StrengthMinimum, e.StealthDisadvantage) : null,
            e.AttackBonus,
            e.DamageBonus,
            e.Effects,
            ItemModifierDto.FromAll(e.Modifiers));
    }
}

public sealed record DamageOverrideDto(
    [property: JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)] string? Dice,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)] string? Type,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)] string? Versatile);

public sealed record RangeOverrideDto(
    [property: JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)] int? Normal,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)] int? Long);

public sealed record ArmorOverrideDto(
    [property: JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)] int? Base,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)] bool? AddDex,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)] int? MaxDex,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)] int? StrengthMinimum,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)] bool? StealthDisadvantage);

public sealed record ItemSystemOverridesDto
{
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public string? Rarity { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public bool? RequiresAttunement { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public DamageOverrideDto? Damage { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public IReadOnlyList<string>? Properties { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public RangeOverrideDto? Range { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public ArmorOverrideDto? Armor { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public int? AttackBonus { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public int? DamageBonus { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public IReadOnlyList<string>? Effects { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public IReadOnlyList<ItemModifierDto>? Modifiers { get; init; }

    public static ItemSystemOverridesDto? From(ItemOverrides o)
    {
        ArgumentNullException.ThrowIfNull(o);
        var result = new ItemSystemOverridesDto
        {
            Rarity = o.Rarity?.ToString(),
            RequiresAttunement = o.RequiresAttunement,
            Damage = o.DamageDice is null && o.DamageType is null && o.VersatileDice is null ? null : new DamageOverrideDto(o.DamageDice, o.DamageType, o.VersatileDice),
            Properties = o.Properties,
            Range = o.RangeNormal is null && o.RangeLong is null ? null : new RangeOverrideDto(o.RangeNormal, o.RangeLong),
            Armor = o.ArmorClassBase is null && o.AddDexModifier is null && o.MaxDexBonus is null && o.StrengthMinimum is null && o.StealthDisadvantage is null
                ? null
                : new ArmorOverrideDto(o.ArmorClassBase, o.AddDexModifier, o.MaxDexBonus, o.StrengthMinimum, o.StealthDisadvantage),
            AttackBonus = o.AttackBonus,
            DamageBonus = o.DamageBonus,
            Effects = o.Effects,
            Modifiers = o.Modifiers is null ? null : ItemModifierDto.FromAll(o.Modifiers),
        };
        return result == new ItemSystemOverridesDto() ? null : result;
    }
}

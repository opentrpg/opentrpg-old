using System.Text.Json;
using System.Text.Json.Serialization;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Application.Items;

public sealed record ItemModifierDto(string Kind, string? Target, int Value)
{
    public ItemModifier ToDomain() => new(EnumNames.Parse<ItemModifierKind>(Kind), Target, Value);
}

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

    public Dnd5eItem ToRules() => new()
    {
        Rarity = Rarity is null ? null : EnumNames.Parse<ItemRarity>(Rarity),
        RequiresAttunement = RequiresAttunement,
        DamageDice = Blank(Damage?.Dice),
        DamageType = Blank(Damage?.Type),
        VersatileDice = Blank(Damage?.Versatile),
        Properties = Clean(Properties),
        RangeNormal = Range?.Normal,
        RangeLong = Range?.Long,
        ArmorClassBase = Armor?.Base,
        AddDexModifier = Armor?.AddDex ?? false,
        MaxDexBonus = Armor?.MaxDex,
        StrengthMinimum = Armor?.StrengthMinimum,
        StealthDisadvantage = Armor?.StealthDisadvantage ?? false,
        Effects = Clean(Effects),
        Modifiers = (Modifiers ?? []).Select(m => m.ToDomain().Normalize()).ToArray(),
    };

    private static string? Blank(string? value) => string.IsNullOrWhiteSpace(value) ? null : value.Trim();

    private static string[] Clean(IReadOnlyList<string>? values) =>
        (values ?? []).Where(v => !string.IsNullOrWhiteSpace(v)).Select(v => v.Trim()).ToArray();
}

public sealed record DamageOverrideDto(string? Dice, string? Type, string? Versatile);

public sealed record RangeOverrideDto(int? Normal, int? Long);

public sealed record ArmorOverrideDto(int? Base, bool? AddDex, int? MaxDex, int? StrengthMinimum, bool? StealthDisadvantage);

public sealed record ItemSystemOverridesDto
{
    public string? Rarity { get; init; }

    public bool? RequiresAttunement { get; init; }

    public DamageOverrideDto? Damage { get; init; }

    public IReadOnlyList<string>? Properties { get; init; }

    public RangeOverrideDto? Range { get; init; }

    public ArmorOverrideDto? Armor { get; init; }

    public int? AttackBonus { get; init; }

    public int? DamageBonus { get; init; }

    public IReadOnlyList<string>? Effects { get; init; }

    public IReadOnlyList<ItemModifierDto>? Modifiers { get; init; }

    public Dnd5eItemOverrides ToDomain() => new()
    {
        DamageDice = Damage?.Dice,
        DamageType = Damage?.Type,
        VersatileDice = Damage?.Versatile,
        Properties = Properties,
        RangeNormal = Range?.Normal,
        RangeLong = Range?.Long,
        ArmorClassBase = Armor?.Base,
        AddDexModifier = Armor?.AddDex,
        MaxDexBonus = Armor?.MaxDex,
        StrengthMinimum = Armor?.StrengthMinimum,
        StealthDisadvantage = Armor?.StealthDisadvantage,
        Rarity = Rarity is { } rarity ? EnumNames.Parse<ItemRarity>(rarity) : null,
        RequiresAttunement = RequiresAttunement,
        AttackBonus = AttackBonus,
        DamageBonus = DamageBonus,
        Effects = Effects,
        Modifiers = Modifiers?.Select(m => m.ToDomain()).ToArray(),
    };
}

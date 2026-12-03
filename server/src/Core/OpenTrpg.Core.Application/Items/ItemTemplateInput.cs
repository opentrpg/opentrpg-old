using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Catalog;

namespace OpenTrpg.Core.Application.Items;

public sealed record ItemTemplateInput
{
    public string Name { get; init; } = string.Empty;

    public string Category { get; init; } = string.Empty;

    public string? Subcategory { get; init; }

    public int? Cost { get; init; }

    public decimal? Weight { get; init; }

    public IReadOnlyList<string>? Description { get; init; }

    public ItemSystemDto System { get; init; } = new();

    public static ItemTemplateInput From(ItemTemplateData d) => new()
    {
        Name = d.Name,
        Category = d.Category.ToString(),
        Subcategory = d.Subcategory,
        Cost = d.Cost,
        Weight = d.WeightLb,
        Description = d.Description,
        System = ItemSystemDto.From(d),
    };

    public ItemTemplateData ToData() => new()
    {
        Name = Name.Trim(),
        Category = EnumNames.Parse<ItemCategory>(Category),
        Subcategory = Subcategory?.Trim() ?? string.Empty,
        Rarity = System.Rarity is null ? null : EnumNames.Parse<ItemRarity>(System.Rarity),
        RequiresAttunement = System.RequiresAttunement,
        Cost = Cost,
        WeightLb = Weight,
        DamageDice = Blank(System.Damage?.Dice),
        DamageType = Blank(System.Damage?.Type),
        VersatileDice = Blank(System.Damage?.Versatile),
        Properties = Clean(System.Properties),
        RangeNormal = System.Range?.Normal,
        RangeLong = System.Range?.Long,
        ArmorClassBase = System.Armor?.Base,
        AddDexModifier = System.Armor?.AddDex,
        MaxDexBonus = System.Armor?.MaxDex,
        StrengthMinimum = System.Armor?.StrengthMinimum,
        StealthDisadvantage = System.Armor?.StealthDisadvantage ?? false,
        Description = Clean(Description),
        Effects = Clean(System.Effects),
        Modifiers = (System.Modifiers ?? []).Select(m => m.ToDomain().Normalize()).ToArray(),
    };

    private static string? Blank(string? value) => string.IsNullOrWhiteSpace(value) ? null : value.Trim();

    private static string[] Clean(IReadOnlyList<string>? values) =>
        (values ?? []).Where(v => !string.IsNullOrWhiteSpace(v)).Select(v => v.Trim()).ToArray();
}

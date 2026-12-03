using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Catalog;
using FluentValidation;

namespace OpenTrpg.Core.Application.Items;

public sealed record ItemTemplateInput
{
    public string Name { get; init; } = string.Empty;

    public string Category { get; init; } = string.Empty;

    public string? Subcategory { get; init; }

    public string? Rarity { get; init; }

    public bool RequiresAttunement { get; init; }

    public int? CostCp { get; init; }

    public decimal? WeightLb { get; init; }

    public string? DamageDice { get; init; }

    public string? DamageType { get; init; }

    public string? VersatileDice { get; init; }

    public IReadOnlyList<string>? Properties { get; init; }

    public int? RangeNormal { get; init; }

    public int? RangeLong { get; init; }

    public int? ArmorClassBase { get; init; }

    public bool? AddDexModifier { get; init; }

    public int? MaxDexBonus { get; init; }

    public int? StrengthMinimum { get; init; }

    public bool StealthDisadvantage { get; init; }

    public IReadOnlyList<string>? Description { get; init; }

    public IReadOnlyList<string>? Effects { get; init; }

    public IReadOnlyList<ItemModifierDto>? Modifiers { get; init; }

    public static ItemTemplateInput From(ItemTemplateData d) => new()
    {
        Name = d.Name,
        Category = d.Category.ToString(),
        Subcategory = d.Subcategory,
        Rarity = d.Rarity?.ToString(),
        RequiresAttunement = d.RequiresAttunement,
        CostCp = d.Cost,
        WeightLb = d.WeightLb,
        DamageDice = d.DamageDice,
        DamageType = d.DamageType,
        VersatileDice = d.VersatileDice,
        Properties = d.Properties,
        RangeNormal = d.RangeNormal,
        RangeLong = d.RangeLong,
        ArmorClassBase = d.ArmorClassBase,
        AddDexModifier = d.AddDexModifier,
        MaxDexBonus = d.MaxDexBonus,
        StrengthMinimum = d.StrengthMinimum,
        StealthDisadvantage = d.StealthDisadvantage,
        Description = d.Description,
        Effects = d.Effects,
        Modifiers = ItemModifierDto.FromAll(d.Modifiers),
    };

    public ItemTemplateData ToData() => new()
    {
        Name = Name.Trim(),
        Category = EnumNames.Parse<ItemCategory>(Category),
        Subcategory = Subcategory?.Trim() ?? string.Empty,
        Rarity = Rarity is null ? null : EnumNames.Parse<ItemRarity>(Rarity),
        RequiresAttunement = RequiresAttunement,
        Cost = CostCp,
        WeightLb = WeightLb,
        DamageDice = Blank(DamageDice),
        DamageType = Blank(DamageType),
        VersatileDice = Blank(VersatileDice),
        Properties = Clean(Properties),
        RangeNormal = RangeNormal,
        RangeLong = RangeLong,
        ArmorClassBase = ArmorClassBase,
        AddDexModifier = AddDexModifier,
        MaxDexBonus = MaxDexBonus,
        StrengthMinimum = StrengthMinimum,
        StealthDisadvantage = StealthDisadvantage,
        Description = Clean(Description),
        Effects = Clean(Effects),
        Modifiers = (Modifiers ?? []).Select(m => m.ToDomain().Normalize()).ToArray(),
    };

    private static string? Blank(string? value) => string.IsNullOrWhiteSpace(value) ? null : value.Trim();

    private static string[] Clean(IReadOnlyList<string>? values) =>
        (values ?? []).Where(v => !string.IsNullOrWhiteSpace(v)).Select(v => v.Trim()).ToArray();
}

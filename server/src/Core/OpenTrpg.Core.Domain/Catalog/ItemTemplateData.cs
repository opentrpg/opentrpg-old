using OpenTrpg.Core.Domain.Items;

namespace OpenTrpg.Core.Domain.Catalog;

public sealed record ItemTemplateData
{
    public required string Name { get; init; }

    public ItemCategory Category { get; init; }

    public string Subcategory { get; init; } = string.Empty;

    public ItemRarity? Rarity { get; init; }

    public bool RequiresAttunement { get; init; }

    public int? Cost { get; init; }

    public decimal? WeightLb { get; init; }

    public string? DamageDice { get; init; }

    public string? DamageType { get; init; }

    public string? VersatileDice { get; init; }

    public IReadOnlyList<string> Properties { get; init; } = [];

    public int? RangeNormal { get; init; }

    public int? RangeLong { get; init; }

    public int? ArmorClassBase { get; init; }

    public bool? AddDexModifier { get; init; }

    public int? MaxDexBonus { get; init; }

    public int? StrengthMinimum { get; init; }

    public bool StealthDisadvantage { get; init; }

    public IReadOnlyList<string> Description { get; init; } = [];

    public IReadOnlyList<string> Effects { get; init; } = [];

    public IReadOnlyList<ItemModifier> Modifiers { get; init; } = [];

    public string? SystemDataJson { get; init; }

    public string? LocalizedNamesJson { get; init; }
}

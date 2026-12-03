using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Items;

public sealed record Dnd5eItemData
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

    public string LocalizedJson { get; init; } = LocalizedText.Empty;

    public Dnd5eItem ToRules()
    {
        if (Rarity is { } rarity && !Enum.IsDefined(rarity))
        {
            throw DomainException.RuleViolation(Strings.ItemRarityInvalid);
        }

        return new Dnd5eItem
        {
            Rarity = Rarity,
            RequiresAttunement = RequiresAttunement,
            DamageDice = DamageDice,
            DamageType = DamageType,
            VersatileDice = VersatileDice,
            Properties = Properties,
            RangeNormal = RangeNormal,
            RangeLong = RangeLong,
            ArmorClassBase = ArmorClassBase,
            AddDexModifier = AddDexModifier ?? false,
            MaxDexBonus = MaxDexBonus,
            StrengthMinimum = StrengthMinimum,
            StealthDisadvantage = StealthDisadvantage,
            Effects = Effects,
            Modifiers = ItemModifier.NormalizeAll(Modifiers) ?? [],
            Extra = ItemJson.Parse(SystemDataJson),
        };
    }

    public ItemTemplateData ToTemplateData()
    {
        var rules = ToRules();
        return new ItemTemplateData
        {
            Name = Name,
            Category = Category.Key(),
            Subcategory = Subcategory,
            Cost = Cost,
            Weight = WeightLb,
            Description = Description,
            LocalizedJson = LocalizedJson,
            SystemJson = rules.ToJson().ToJsonString(),
            SystemTags = rules.Tags(),
        };
    }
}

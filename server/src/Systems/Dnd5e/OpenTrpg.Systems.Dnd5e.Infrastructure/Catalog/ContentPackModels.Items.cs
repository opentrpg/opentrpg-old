
namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed class PackItemJson
{
    public string? Index { get; set; }

    public string? Name { get; set; }

    public Dictionary<string, PackItemTextsJson?>? Localized { get; set; }

    public string? Category { get; set; }

    public string? Subcategory { get; set; }

    public string? Rarity { get; set; }

    public bool? RequiresAttunement { get; set; }

    public int? CostCp { get; set; }

    public decimal? WeightLb { get; set; }

    public string? DamageDice { get; set; }

    public string? DamageType { get; set; }

    public string? VersatileDice { get; set; }

    public List<string?>? Properties { get; set; }

    public int? RangeNormal { get; set; }

    public int? RangeLong { get; set; }

    public int? ArmorClassBase { get; set; }

    public bool? AddDexModifier { get; set; }

    public int? MaxDexBonus { get; set; }

    public int? StrengthMinimum { get; set; }

    public bool? StealthDisadvantage { get; set; }

    public List<string?>? Description { get; set; }

    public List<string?>? Effects { get; set; }

    public List<PackModifierJson?>? Modifiers { get; set; }

    public PackWeaponJson? Weapon { get; set; }

    public List<PackItemModeJson?>? Modes { get; set; }

    public string? DefaultMode { get; set; }

    public string? SwitchCost { get; set; }

    public string? SwitchText { get; set; }

    public PackArmorJson? Armor { get; set; }

    public bool? Tool { get; set; }

    public bool? Ammunition { get; set; }

    public PackFirearmJson? Firearm { get; set; }

    public List<PackStartingItemJson?>? Contents { get; set; }

    public List<string?>? AttunementClasses { get; set; }

    public PackGraftJson? Graft { get; set; }

    public PackUsesJson? Uses { get; set; }

    public string? Sound { get; set; }

    public PackProvenanceJson? Provenance { get; set; }
}

internal sealed class PackWeaponJson
{
    public string? Category { get; set; }

    public string? Range { get; set; }

    public string? Damage { get; set; }

    public string? DamageType { get; set; }

    public string? VersatileDamage { get; set; }

    public List<string?>? Properties { get; set; }

    public int? RangeNormal { get; set; }

    public int? RangeLong { get; set; }

    public string? Special { get; set; }

    public Dictionary<string, PackWeaponTextsJson?>? Localized { get; set; }

    public bool? AddAbilityToDamage { get; set; }

    public Dictionary<string, int?>? Requires { get; set; }
}

internal sealed class PackItemModeJson
{
    public string? Key { get; set; }

    public string? Name { get; set; }

    public Dictionary<string, PackNameTextsJson?>? Localized { get; set; }

    public PackWeaponJson? Weapon { get; set; }

    public string? ProficiencyAs { get; set; }

    public List<PackModifierJson?>? Modifiers { get; set; }
}

internal sealed class PackArmorJson
{
    public string? Category { get; set; }

    public int? BaseAc { get; set; }

    public bool? DexBonus { get; set; }

    public int? MaxDexBonus { get; set; }

    public int? StrMin { get; set; }

    public bool? Exotic { get; set; }

    public bool? StealthDisadvantage { get; set; }
}

internal sealed class PackFirearmJson
{
    public int? Reload { get; set; }

    public int? Misfire { get; set; }

    public string? Era { get; set; }
}

internal sealed class PackModifierJson
{
    public string? Kind { get; set; }

    public string? Target { get; set; }

    public int? Value { get; set; }
}

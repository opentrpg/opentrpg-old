using System.Text.Json.Serialization;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed class PackOriginChoicesJson
{
    public PackAbilityBonusChoiceJson? AbilityBonuses { get; set; }

    public List<PackGrantGroupJson?>? Skills { get; set; }

    public List<PackGrantGroupJson?>? Languages { get; set; }

    public List<PackGrantGroupJson?>? Tools { get; set; }

    public PackCantripChoiceJson? Cantrip { get; set; }

    public PackFeatChoiceJson? Feats { get; set; }

    public List<PackTraitOptionChoiceJson?>? TraitOptions { get; set; }
}

internal sealed class PackAbilityBonusChoiceJson
{
    public int? Choose { get; set; }

    public int? Amount { get; set; }

    public List<PackOptionRefJson?>? From { get; set; }
}

internal sealed class PackPickChoiceJson
{
    public int? Choose { get; set; }

    public List<PackOptionRefJson?>? From { get; set; }
}

internal sealed class PackGrantGroupJson
{
    public string? Key { get; set; }

    public string? Label { get; set; }

    public Dictionary<string, PackLabelTextsJson?>? Localized { get; set; }

    public List<PackOptionRefJson?>? Fixed { get; set; }

    public int? Choose { get; set; }

    public List<PackOptionRefJson?>? From { get; set; }

    public PackItemCategoryFilterJson? FromCategory { get; set; }
}

internal sealed class PackItemCategoryFilterJson
{
    public string? Category { get; set; }

    public string? Subcategory { get; set; }
}

[JsonConverter(typeof(PackOptionRefConverter))]
internal sealed class PackOptionRefJson
{
    public string? Index { get; set; }

    public string? Name { get; set; }
}

internal sealed class PackCantripChoiceJson
{
    public int? Choose { get; set; }

    public string? SpellList { get; set; }

    public List<PackOptionRefJson?>? From { get; set; }
}

internal sealed class PackFeatChoiceJson
{
    public int? Choose { get; set; }

    public string? SetId { get; set; }
}

internal sealed class PackTraitOptionChoiceJson
{
    public string? Key { get; set; }

    public string? Name { get; set; }

    public Dictionary<string, PackNameTextsJson?>? Localized { get; set; }

    public int? Choose { get; set; }

    public List<PackTraitOptionJson?>? Options { get; set; }
}

internal sealed class PackTraitOptionJson
{
    public string? Index { get; set; }

    public string? Name { get; set; }

    public Dictionary<string, PackNamedTextsJson?>? Localized { get; set; }

    public List<string?>? Description { get; set; }

    public string? DamageType { get; set; }

    public PackBreathWeaponJson? BreathWeapon { get; set; }
}

internal sealed class PackBreathWeaponJson
{
    public string? Name { get; set; }

    public Dictionary<string, PackNameTextsJson?>? Localized { get; set; }

    public string? Area { get; set; }

    public string? Save { get; set; }

    public Dictionary<string, string?>? DamageByLevel { get; set; }

    public string? Scale { get; set; }
}

internal sealed class PackAbilityBonusJson
{
    public string? Ability { get; set; }

    public int? Bonus { get; set; }
}

[JsonConverter(typeof(PackTraitConverter))]
internal sealed class PackTraitJson
{
    public string? Index { get; set; }

    public string? Name { get; set; }

    public Dictionary<string, PackNamedTextsJson?>? Localized { get; set; }

    public List<string?>? Description { get; set; }

    public PackResourceJson? Resource { get; set; }

    public List<PackTriggerJson?>? Triggers { get; set; }

    public List<PackCounterJson?>? Counters { get; set; }

    public List<PackCounterSourceRefJson?>? CounterSources { get; set; }

    public List<PackCounterActionJson?>? CounterActions { get; set; }

    [JsonIgnore]
    public bool IsReference { get; set; }

    public PackProvenanceJson? Provenance { get; set; }
}

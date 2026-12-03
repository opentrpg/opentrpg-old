using System.Text.Json.Serialization;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed class PackSpellJson
{
    public string? Index { get; set; }

    public string? Name { get; set; }

    public Dictionary<string, PackSpellTextsJson?>? Localized { get; set; }

    public string? Trigger { get; set; }

    public int? Level { get; set; }

    public string? School { get; set; }

    public string? CastingTime { get; set; }

    public string? Range { get; set; }

    public List<string?>? Components { get; set; }

    public string? Material { get; set; }

    public string? Duration { get; set; }

    public bool? Concentration { get; set; }

    public bool? Ritual { get; set; }

    public List<string?>? Description { get; set; }

    public List<string?>? HigherLevel { get; set; }

    public List<string?>? Classes { get; set; }

    public List<string?>? Lists { get; set; }

    public List<string?>? Subclasses { get; set; }

    public List<string?>? Tags { get; set; }

    public string? AttackType { get; set; }

    [JsonConverter(typeof(SingleOrListConverter<PackSpellDamageJson>))]
    public List<PackSpellDamageJson?>? Damage { get; set; }

    public Dictionary<string, string?>? HealAtSlotLevel { get; set; }

    public string? DcAbility { get; set; }

    public string? Category { get; set; }

    public string? Sound { get; set; }

    public PackProvenanceJson? Provenance { get; set; }
}

internal sealed class PackSpellDamageJson
{
    public string? Type { get; set; }

    public Dictionary<string, string?>? AtSlotLevel { get; set; }

    public Dictionary<string, string?>? AtCharacterLevel { get; set; }
}

internal sealed class PackRaceJson
{
    public string? Extends { get; set; }

    public string? Index { get; set; }

    public string? Name { get; set; }

    public Dictionary<string, PackRaceTextsJson?>? Localized { get; set; }

    public int? Speed { get; set; }

    public string? Size { get; set; }

    public string? SizeDescription { get; set; }

    public List<PackAbilityBonusJson?>? AbilityBonuses { get; set; }

    public List<string?>? Languages { get; set; }

    public string? Age { get; set; }

    public string? Alignment { get; set; }

    public List<PackTraitJson?>? Traits { get; set; }

    public List<PackSubraceJson?>? Subraces { get; set; }

    public PackOriginChoicesJson? Choices { get; set; }

    public List<string?>? Resistances { get; set; }

    public PackGrantsJson? Grants { get; set; }

    public PackHeightWeightJson? HeightWeight { get; set; }

    public PackProvenanceJson? Provenance { get; set; }
}

internal sealed class PackHeightWeightJson
{
    public int? BaseHeightInches { get; set; }

    public string? HeightModifier { get; set; }

    public int? BaseWeightPounds { get; set; }

    public string? WeightModifier { get; set; }
}

internal sealed class PackSubraceJson
{
    public string? Index { get; set; }

    public string? Name { get; set; }

    public Dictionary<string, PackSubraceTextsJson?>? Localized { get; set; }

    public string? Description { get; set; }

    public List<PackAbilityBonusJson?>? AbilityBonuses { get; set; }

    public List<PackTraitJson?>? Traits { get; set; }

    public PackOriginChoicesJson? Choices { get; set; }

    public List<string?>? Resistances { get; set; }

    public int? Speed { get; set; }

    public PackGrantsJson? Grants { get; set; }

    public PackHeightWeightJson? HeightWeight { get; set; }

    public PackProvenanceJson? Provenance { get; set; }
}

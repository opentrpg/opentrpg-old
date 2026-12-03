using System.Text.Json;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed class PackOptionSetJson
{
    public string? SetId { get; set; }

    public string? Name { get; set; }

    public Dictionary<string, PackNameTextsJson?>? Localized { get; set; }

    public List<PackOptionJson?>? Options { get; set; }

    public PackProvenanceJson? Provenance { get; set; }
}

internal sealed class PackOptionJson
{
    public string? Index { get; set; }

    public string? Name { get; set; }

    public Dictionary<string, PackOptionTextsJson?>? Localized { get; set; }

    public string? Trigger { get; set; }

    public List<string?>? Description { get; set; }

    public string? PrerequisitesText { get; set; }

    public PackPrerequisitesJson? Prerequisites { get; set; }

    public List<PackChoiceModifierJson?>? Modifiers { get; set; }

    public List<PackTriggerJson?>? Triggers { get; set; }

    public List<PackCounterJson?>? Counters { get; set; }

    public List<PackCounterSourceRefJson?>? CounterSources { get; set; }

    public List<PackCounterActionJson?>? CounterActions { get; set; }

    public PackAbilityIncreaseJson? AbilityIncrease { get; set; }

    public PackGrantsJson? Grants { get; set; }

    public PackResourceJson? Resource { get; set; }

    public PackOptionCostJson? Cost { get; set; }

    public List<PackLevelChoiceJson?>? Choices { get; set; }

    public List<PackLevelChoiceJson?>? LevelChoices { get; set; }

    public PackItemEffectsJson? ItemEffects { get; set; }

    public PackEntityJson? Entity { get; set; }

    public string? Parent { get; set; }

    public PackEntityUpgradeJson? EntityUpgrade { get; set; }

    public string? Sound { get; set; }

    public PackProvenanceJson? Provenance { get; set; }
}

internal sealed class PackOptionCostJson
{
    public string? Resource { get; set; }

    public int? Amount { get; set; }
}

internal sealed class PackPrerequisitesJson
{
    public int? MinLevel { get; set; }

    public string? PactBoon { get; set; }

    public string? Cantrip { get; set; }

    public Dictionary<string, int?>? Abilities { get; set; }

    public List<string?>? Races { get; set; }

    public PackProficiencyPrerequisiteJson? Proficiency { get; set; }

    public bool? Spellcasting { get; set; }

    public List<string?>? Subclasses { get; set; }

    public List<string?>? Options { get; set; }

    public List<PackPrerequisitesJson?>? AnyOf { get; set; }

    public string? ClassFeature { get; set; }

    public List<string?>? Classes { get; set; }

    public int? CharacterLevel { get; set; }

    public int? SpellcastingAbilityMin { get; set; }

    public List<string?>? Sizes { get; set; }
}

internal sealed class PackProficiencyPrerequisiteJson
{
    public List<string?>? Armor { get; set; }

    public List<string?>? Weapon { get; set; }
}

internal sealed class PackChoiceModifierJson
{
    public string? Kind { get; set; }

    public string? Target { get; set; }

    public JsonElement? Value { get; set; }

    public JsonElement? Condition { get; set; }

    public List<string?>? Abilities { get; set; }

    public bool? AllowShield { get; set; }

    public Dictionary<string, string?>? DieByLevel { get; set; }

    public List<string?>? Weapons { get; set; }

    public bool? SimpleMelee { get; set; }

    public string? Scale { get; set; }

    public List<string?>? Tags { get; set; }
}

internal sealed class PackAbilityIncreaseJson
{
    public int? Amount { get; set; }

    public List<string?>? From { get; set; }
}

internal sealed class PackGrantsJson
{
    public List<string?>? Skills { get; set; }

    public List<string?>? Cantrips { get; set; }

    public List<PackGrantedSpellJson?>? Spells { get; set; }

    public List<string?>? Armor { get; set; }

    public List<string?>? Weapons { get; set; }

    public List<string?>? Tools { get; set; }

    public List<string?>? Languages { get; set; }

    public List<string?>? SavingThrows { get; set; }

    public string? SpellcastingAbility { get; set; }

    public List<string?>? Options { get; set; }

    public List<string?>? Resistances { get; set; }

    public List<string?>? Immunities { get; set; }

    public List<string?>? ConditionImmunities { get; set; }

    public string? Size { get; set; }

    public PackRemoveSavingThrowsJson? RemoveSavingThrows { get; set; }

    public int? SkillChoicesDelta { get; set; }

    public List<string?>? RemoveSkills { get; set; }

    public List<PackNaturalWeaponJson?>? NaturalWeapons { get; set; }

    public bool? IgnoreArmorStrength { get; set; }
}

internal sealed class PackRemoveSavingThrowsJson
{
    public int? Choose { get; set; }

    public List<string?>? From { get; set; }
}

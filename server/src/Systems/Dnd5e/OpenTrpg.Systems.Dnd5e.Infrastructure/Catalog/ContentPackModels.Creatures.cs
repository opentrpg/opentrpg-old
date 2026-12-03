
namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed class PackCreatureJson
{
    public string? Index { get; set; }

    public string? Name { get; set; }

    public Dictionary<string, PackCreatureTextsJson?>? Localized { get; set; }

    public string? Size { get; set; }

    public string? Type { get; set; }

    public string? Subtype { get; set; }

    public string? Alignment { get; set; }

    public int? ArmorClass { get; set; }

    public string? ArmorClassType { get; set; }

    public int? HitPoints { get; set; }

    public string? HitDice { get; set; }

    public string? HitPointsRoll { get; set; }

    public Dictionary<string, PackSpeedJson?>? Speed { get; set; }

    public Dictionary<string, int?>? Abilities { get; set; }

    public Dictionary<string, int?>? SavingThrows { get; set; }

    public Dictionary<string, int?>? Skills { get; set; }

    public List<string?>? DamageVulnerabilities { get; set; }

    public List<string?>? DamageResistances { get; set; }

    public List<string?>? DamageImmunities { get; set; }

    public List<string?>? ConditionImmunities { get; set; }

    public Dictionary<string, string?>? Senses { get; set; }

    public int? PassivePerception { get; set; }

    public string? Languages { get; set; }

    public double? ChallengeRating { get; set; }

    public int? Xp { get; set; }

    public int? ProficiencyBonus { get; set; }

    public List<PackCreatureActionJson?>? Traits { get; set; }

    public List<PackCreatureActionJson?>? Actions { get; set; }

    public List<PackCreatureActionJson?>? Reactions { get; set; }

    public List<PackCreatureActionJson?>? LegendaryActions { get; set; }

    public List<string?>? Description { get; set; }

    public bool? CompanionOnly { get; set; }

    public string? SameAs { get; set; }

    public PackProvenanceJson? Provenance { get; set; }
}

internal sealed class PackCreatureActionJson
{
    public string? Name { get; set; }

    public string? Description { get; set; }

    public Dictionary<string, PackCreatureActionTextsJson?>? Localized { get; set; }

    public int? AttackBonus { get; set; }

    public List<PackCreatureDamageJson?>? Damage { get; set; }

    public PackCreatureSaveJson? Save { get; set; }

    public bool? Multiattack { get; set; }

    public PackCreatureUsageJson? Usage { get; set; }
}

internal sealed class PackCreatureUsageJson
{
    public int? Max { get; set; }

    public string? Recharge { get; set; }

    public PackRechargeRollJson? RechargeRoll { get; set; }
}

internal sealed class PackCreatureDamageJson
{
    public string? Dice { get; set; }

    public string? Type { get; set; }
}

internal sealed class PackCreatureSaveJson
{
    public int? Dc { get; set; }

    public string? Ability { get; set; }
}

internal sealed class PackConditionDefinitionJson
{
    public string? Index { get; set; }

    public string? Name { get; set; }

    public Dictionary<string, PackNamedTextsJson?>? Localized { get; set; }

    public List<string?>? Description { get; set; }

    public PackProvenanceJson? Provenance { get; set; }
}

internal sealed class PackRuleJson
{
    public string? Index { get; set; }

    public string? Title { get; set; }

    public Dictionary<string, PackRuleTextsJson?>? Localized { get; set; }

    public string? Category { get; set; }

    public List<string?>? Body { get; set; }

    public List<string?>? Tags { get; set; }

    public PackProvenanceJson? Provenance { get; set; }
}

internal sealed class PackReferenceJson
{
    public List<PackReferenceEntryJson?>? Languages { get; set; }

    public List<PackReferenceEntryJson?>? WeaponProperties { get; set; }

    public List<PackReferenceEntryJson?>? EquipmentCategories { get; set; }

    public List<PackReferenceEntryJson?>? DamageTypes { get; set; }

    public List<PackReferenceEntryJson?>? MagicSchools { get; set; }

    public List<PackReferenceEntryJson?>? Tools { get; set; }

    public List<PackReferenceEntryJson?>? SpellTags { get; set; }

    public List<PackReferenceEntryJson?>? ArmorProperties { get; set; }
}

internal sealed class PackReferenceEntryJson
{
    public string? Index { get; set; }

    public string? Name { get; set; }

    public Dictionary<string, PackNamedTextsJson?>? Localized { get; set; }

    public List<string?>? Description { get; set; }

    public List<string?>? Items { get; set; }

    public List<string?>? Spells { get; set; }

    public PackProvenanceJson? Provenance { get; set; }
}

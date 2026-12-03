namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed class PackSubclassJson
{
    public string? Index { get; set; }

    public string? Name { get; set; }

    public Dictionary<string, PackSubclassTextsJson?>? Localized { get; set; }

    public List<PackPanelRowJson?>? Panel { get; set; }

    public string? Flavor { get; set; }

    public List<string?>? Description { get; set; }

    public List<PackSubclassLevelJson?>? Levels { get; set; }

    public List<PackFeatureJson?>? Features { get; set; }

    public List<PackLevelChoiceJson?>? LevelChoices { get; set; }

    public PackSubclassSpellcastingJson? Spellcasting { get; set; }

    public List<PackExpandedSpellJson?>? ExpandedSpellList { get; set; }

    public PackPrerequisitesJson? Prerequisites { get; set; }

    public string? PrerequisitesText { get; set; }

    public PackProvenanceJson? Provenance { get; set; }
}

internal sealed class PackExpandedSpellJson
{
    public string? Index { get; set; }

    public int? Level { get; set; }

    public List<string?>? Tags { get; set; }
}

internal sealed class PackSubclassSpellcastingJson
{
    public string? Progression { get; set; }

    public Dictionary<string, List<int?>?>? Slots { get; set; }

    public string? Ability { get; set; }

    public int? FromLevel { get; set; }

    public string? SpellList { get; set; }

    public Dictionary<string, int?>? CantripsKnown { get; set; }

    public Dictionary<string, int?>? SpellsKnown { get; set; }
}

internal sealed class PackSubclassLevelJson
{
    public int? Level { get; set; }

    public List<PackFeatureJson?>? Features { get; set; }

    public PackGrantsJson? Grants { get; set; }
}

internal sealed class PackFeatureJson
{
    public string? Index { get; set; }

    public string? Name { get; set; }

    public Dictionary<string, PackFeatureTextsJson?>? Localized { get; set; }

    public string? Trigger { get; set; }

    public int? Level { get; set; }

    public List<string?>? Description { get; set; }

    public PackResourceJson? Resource { get; set; }

    public PackCompanionJson? Companion { get; set; }

    public PackEntityJson? Entity { get; set; }

    public List<PackChoiceModifierJson?>? Modifiers { get; set; }

    public List<PackTriggerJson?>? Triggers { get; set; }

    public List<PackCounterJson?>? Counters { get; set; }

    public List<PackCounterSourceRefJson?>? CounterSources { get; set; }

    public List<PackCounterActionJson?>? CounterActions { get; set; }

    public PackItemEnhancementJson? ItemEnhancement { get; set; }

    public string? Sound { get; set; }

    public PackProvenanceJson? Provenance { get; set; }
}

internal sealed class PackItemEnhancementJson
{
    public List<string?>? OptionSets { get; set; }

    public Dictionary<string, int?>? MaxPerItemByLevel { get; set; }

    public string? Scale { get; set; }
}

internal sealed class PackItemEffectsJson
{
    public List<string?>? AppliesTo { get; set; }

    public int? AttackBonus { get; set; }

    public int? DamageBonus { get; set; }

    public int? ArmorClassBonus { get; set; }

    public List<string?>? AddProperties { get; set; }

    public int? DamageStep { get; set; }

    public string? DamageType { get; set; }

    public PackUsesJson? Uses { get; set; }
}

internal sealed class PackGraftJson
{
    public string? Slot { get; set; }
}

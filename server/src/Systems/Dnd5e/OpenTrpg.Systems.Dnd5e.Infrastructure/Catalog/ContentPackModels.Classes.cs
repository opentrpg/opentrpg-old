using System.Text.Json;
using System.Text.Json.Serialization;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed class PackClassJson
{
    public string? Extends { get; set; }

    public string? Index { get; set; }

    public string? Name { get; set; }

    public Dictionary<string, PackClassTextsJson?>? Localized { get; set; }

    public int? HitDie { get; set; }

    public List<string?>? SavingThrows { get; set; }

    public PackClassProficienciesJson? Proficiencies { get; set; }

    public PackPickChoiceJson? SkillChoices { get; set; }

    public PackStartingEquipmentJson? StartingEquipment { get; set; }

    public string? StartingEquipmentText { get; set; }

    public PackMulticlassingJson? Multiclassing { get; set; }

    public PackClassSpellcastingJson? Spellcasting { get; set; }

    public string? SpellcastingAbility { get; set; }

    public string? MulticlassSpellcasting { get; set; }

    public string? SpellPreparation { get; set; }

    public PackSpellbookJson? Spellbook { get; set; }

    public List<PackPanelRowJson?>? Panel { get; set; }

    public string? Color { get; set; }

    public string? SubclassFlavor { get; set; }

    public int? SubclassLevel { get; set; }

    public List<string?>? Description { get; set; }

    public List<PackClassLevelJson?>? Levels { get; set; }

    public List<PackFeatureJson?>? Features { get; set; }

    public List<PackClassResourceJson?>? Resources { get; set; }

    public List<PackSubclassJson?>? Subclasses { get; set; }

    public JsonElement? SpellList { get; set; }

    public List<PackLevelChoiceJson?>? LevelChoices { get; set; }

    public bool? Auxiliary { get; set; }

    public PackPrerequisitesJson? Prerequisites { get; set; }

    public string? PrerequisitesText { get; set; }

    public bool? CountsAsCasterLevel { get; set; }

    [JsonConverter(typeof(SingleOrListConverter<PackClassSaveDcJson>))]
    public List<PackClassSaveDcJson?>? SaveDc { get; set; }

    public PackProvenanceJson? Provenance { get; set; }
}

internal sealed class PackClassSaveDcJson
{
    public string? Name { get; set; }

    public string? Ability { get; set; }

    public Dictionary<string, PackShortNameTextsJson?>? Localized { get; set; }
}

internal sealed class PackClassProficienciesJson
{
    public List<string?>? Armor { get; set; }

    public List<string?>? Weapons { get; set; }

    public List<string?>? Tools { get; set; }
}

internal sealed class PackSpellbookJson
{
    public int? StartingSpells { get; set; }
}

internal sealed class PackMulticlassingJson
{
    public Dictionary<string, JsonElement>? Prerequisites { get; set; }

    public PackMulticlassProficienciesJson? Proficiencies { get; set; }

    public Dictionary<string, PackLevelProficienciesJson?>? ProficienciesByLevel { get; set; }
}

internal sealed class PackLevelProficienciesJson
{
    public List<string?>? Armor { get; set; }

    public List<string?>? Weapons { get; set; }

    public List<string?>? Tools { get; set; }
}

internal sealed class PackMulticlassProficienciesJson
{
    public List<string?>? Armor { get; set; }

    public List<string?>? Weapons { get; set; }

    public List<string?>? Tools { get; set; }

    public int? Skills { get; set; }

    public string? SkillsFrom { get; set; }
}

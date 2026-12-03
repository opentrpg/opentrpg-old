using System.Globalization;
using System.Text.Json;
using System.Text.Json.Serialization;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Tools.SrdPack;

internal static partial class SrdDataset
{
    private sealed class ReferenceJson
    {
        public string? Index { get; set; }

        public string? Name { get; set; }
    }

    private sealed class CostJson
    {
        public int? Quantity { get; set; }

        public string? Unit { get; set; }
    }

    private sealed class ClassJson
    {
        public string Index { get; set; } = string.Empty;

        public string? Name { get; set; }

        public int? HitDie { get; set; }

        public List<ReferenceJson>? Proficiencies { get; set; }

        public List<ReferenceJson>? SavingThrows { get; set; }

        public List<ProficiencyChoiceJson>? ProficiencyChoices { get; set; }

        public List<StartingEquipmentJson>? StartingEquipment { get; set; }

        public List<EquipmentOptionJson>? StartingEquipmentOptions { get; set; }

        public ClassSpellcastingJson? Spellcasting { get; set; }

        public MultiClassingJson? MultiClassing { get; set; }
    }

    private sealed class ProficiencyChoiceJson
    {
        public int? Choose { get; set; }

        public ProficiencyChoiceSourceJson? From { get; set; }
    }

    private sealed class ProficiencyChoiceSourceJson
    {
        public List<ProficiencyChoiceOptionJson>? Options { get; set; }
    }

    private sealed class ProficiencyChoiceOptionJson
    {
        public ReferenceJson? Item { get; set; }
    }

    private sealed class ClassSpellcastingJson
    {
        public ReferenceJson? SpellcastingAbility { get; set; }
    }

    private sealed class StartingEquipmentJson
    {
        public ReferenceJson? Equipment { get; set; }

        public int? Quantity { get; set; }
    }

    private sealed class EquipmentOptionJson
    {
        public string? Desc { get; set; }

        public int? Choose { get; set; }

        public EquipmentOptionSourceJson? From { get; set; }
    }

    private sealed class EquipmentOptionSourceJson
    {
        public string? OptionSetType { get; set; }

        public ReferenceJson? EquipmentCategory { get; set; }

        public List<EquipmentOptionItemJson>? Options { get; set; }
    }

    private sealed class EquipmentOptionItemJson
    {
        public string? OptionType { get; set; }

        public int? Count { get; set; }

        public ReferenceJson? Of { get; set; }

        public List<EquipmentOptionItemJson>? Items { get; set; }

        public EquipmentOptionJson? Choice { get; set; }

        public List<JsonElement>? Prerequisites { get; set; }
    }

    private sealed class EquipmentCategoryJson
    {
        public string Index { get; set; } = string.Empty;

        public string? Name { get; set; }

        public List<ReferenceJson>? Equipment { get; set; }
    }

    private sealed class LevelJson
    {
        public string Index { get; set; } = string.Empty;

        public int? Level { get; set; }

        public int? AbilityScoreBonuses { get; set; }

        public int? ProfBonus { get; set; }

        public List<ReferenceJson>? Features { get; set; }

        public JsonElement? Spellcasting { get; set; }

        public JsonElement? ClassSpecific { get; set; }

        public ReferenceJson? Class { get; set; }

        public ReferenceJson? Subclass { get; set; }
    }

    private sealed class SubclassJson
    {
        public string Index { get; set; } = string.Empty;

        public string? Name { get; set; }

        public ReferenceJson? Class { get; set; }

        public string? SubclassFlavor { get; set; }

        public List<string>? Desc { get; set; }
    }

    private sealed class FeatureJson
    {
        public string Index { get; set; } = string.Empty;

        public string? Name { get; set; }

        public int? Level { get; set; }

        public ReferenceJson? Class { get; set; }

        public ReferenceJson? Subclass { get; set; }

        public List<string>? Desc { get; set; }
    }

    private sealed class AbilityBonusJson
    {
        public ReferenceJson? AbilityScore { get; set; }

        public int? Bonus { get; set; }
    }
}

using System.Globalization;
using System.Text.Json;
using System.Text.Json.Serialization;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Tools.SrdPack;

internal static partial class SrdDataset
{
    private sealed class RaceJson
    {
        public string Index { get; set; } = string.Empty;

        public string? Name { get; set; }

        public int? Speed { get; set; }

        public List<AbilityBonusJson>? AbilityBonuses { get; set; }

        public string? Alignment { get; set; }

        public string? Age { get; set; }

        public string? Size { get; set; }

        public string? SizeDescription { get; set; }

        public List<ReferenceJson>? Languages { get; set; }

        public List<ReferenceJson>? Traits { get; set; }

        public List<ReferenceJson>? Subraces { get; set; }

        public OptionSetJson? AbilityBonusOptions { get; set; }

        public OptionSetJson? LanguageOptions { get; set; }

        public OptionSetJson? StartingProficiencyOptions { get; set; }
    }

    private sealed class OptionSetJson
    {
        public int? Choose { get; set; }

        public OptionSetSourceJson? From { get; set; }
    }

    private sealed class OptionSetSourceJson
    {
        public string? OptionSetType { get; set; }

        public List<OptionSetItemJson>? Options { get; set; }
    }

    private sealed class OptionSetItemJson
    {
        public string? OptionType { get; set; }

        public ReferenceJson? Item { get; set; }

        public ReferenceJson? AbilityScore { get; set; }

        public int? Bonus { get; set; }
    }

    private sealed class BreathWeaponJson
    {
        public string? Name { get; set; }

        public AreaJson? AreaOfEffect { get; set; }

        public SpellDcJson? Dc { get; set; }

        public List<SpellDamagePartJson>? Damage { get; set; }
    }

    private sealed class AreaJson
    {
        public int? Size { get; set; }

        public string? Type { get; set; }
    }

    private sealed class SubraceJson
    {
        public string Index { get; set; } = string.Empty;

        public string? Name { get; set; }

        public ReferenceJson? Race { get; set; }

        public List<string>? Desc { get; set; }

        public List<AbilityBonusJson>? AbilityBonuses { get; set; }

        public List<ReferenceJson>? RacialTraits { get; set; }

        public OptionSetJson? AbilityBonusOptions { get; set; }

        public OptionSetJson? LanguageOptions { get; set; }

        public OptionSetJson? StartingProficiencyOptions { get; set; }
    }

    private sealed class TraitJson
    {
        public string Index { get; set; } = string.Empty;

        public string? Name { get; set; }

        public List<string>? Desc { get; set; }

        public List<ReferenceJson>? Races { get; set; }

        public List<ReferenceJson>? Subraces { get; set; }

        public OptionSetJson? ProficiencyChoices { get; set; }

        public List<ReferenceJson>? Proficiencies { get; set; }

        public OptionSetJson? LanguageOptions { get; set; }

        public JsonElement? TraitSpecific { get; set; }
    }

    private sealed class SpellJson
    {
        public string Index { get; set; } = string.Empty;

        public string? Name { get; set; }

        public List<string>? Desc { get; set; }

        public List<string>? HigherLevel { get; set; }

        public string? Range { get; set; }

        public List<string>? Components { get; set; }

        public string? Material { get; set; }

        public bool? Ritual { get; set; }

        public string? Duration { get; set; }

        public bool? Concentration { get; set; }

        public string? CastingTime { get; set; }

        public int? Level { get; set; }

        public string? AttackType { get; set; }

        public JsonElement? Damage { get; set; }

        public JsonElement? HealAtSlotLevel { get; set; }

        public SpellDcJson? Dc { get; set; }

        public ReferenceJson? School { get; set; }

        public List<ReferenceJson>? Classes { get; set; }

        public List<ReferenceJson>? Subclasses { get; set; }
    }

    private sealed class SpellDcJson
    {
        public ReferenceJson? DcType { get; set; }
    }

    private sealed class SpellDamagePartJson
    {
        public ReferenceJson? DamageType { get; set; }

        public Dictionary<string, string>? DamageAtSlotLevel { get; set; }

        public Dictionary<string, string>? DamageAtCharacterLevel { get; set; }
    }
}

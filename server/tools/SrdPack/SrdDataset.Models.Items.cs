using System.Globalization;
using System.Text.Json;
using System.Text.Json.Serialization;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Tools.SrdPack;

internal static partial class SrdDataset
{
    private sealed class DamageJson
    {
        public string? DamageDice { get; set; }

        public ReferenceJson? DamageType { get; set; }
    }

    private sealed class RangeJson
    {
        public int? Normal { get; set; }

        public int? Long { get; set; }
    }

    private sealed class ArmorClassJson
    {
        public int? Base { get; set; }

        public bool? DexBonus { get; set; }

        public int? MaxBonus { get; set; }
    }

    private sealed class ContentJson
    {
        public ReferenceJson? Item { get; set; }

        public int? Quantity { get; set; }
    }

    private sealed class SpeedJson
    {
        public decimal? Quantity { get; set; }

        public string? Unit { get; set; }
    }

    private sealed class EquipmentJson
    {
        public string Index { get; set; } = string.Empty;

        public string? Name { get; set; }

        public ReferenceJson? EquipmentCategory { get; set; }

        public string? WeaponCategory { get; set; }

        public string? WeaponRange { get; set; }

        public string? CategoryRange { get; set; }

        public string? ArmorCategory { get; set; }

        public ReferenceJson? GearCategory { get; set; }

        public string? ToolCategory { get; set; }

        public string? VehicleCategory { get; set; }

        public CostJson? Cost { get; set; }

        public decimal? Weight { get; set; }

        public DamageJson? Damage { get; set; }

        public DamageJson? TwoHandedDamage { get; set; }

        public RangeJson? Range { get; set; }

        public RangeJson? ThrowRange { get; set; }

        public List<ReferenceJson>? Properties { get; set; }

        public ArmorClassJson? ArmorClass { get; set; }

        public int? StrMinimum { get; set; }

        public bool? StealthDisadvantage { get; set; }

        public List<string>? Desc { get; set; }

        public List<string>? Special { get; set; }

        public int? Quantity { get; set; }

        public List<ContentJson>? Contents { get; set; }

        public SpeedJson? Speed { get; set; }

        public string? Capacity { get; set; }
    }

    private sealed class MagicItemJson
    {
        public string Index { get; set; } = string.Empty;

        public string? Name { get; set; }

        public ReferenceJson? EquipmentCategory { get; set; }

        public ReferenceJson? Rarity { get; set; }

        public List<string>? Desc { get; set; }
    }

    private sealed class LanguageJson
    {
        public string Index { get; set; } = string.Empty;

        public string? Name { get; set; }

        public string? Type { get; set; }

        public string? Script { get; set; }

        public List<string>? TypicalSpeakers { get; set; }
    }

    private sealed class DescribedJson
    {
        public string Index { get; set; } = string.Empty;

        public string? Name { get; set; }

        public List<string>? Desc { get; set; }
    }

    private sealed class ConditionJson
    {
        public string Index { get; set; } = string.Empty;

        public string? Name { get; set; }

        public List<string>? Desc { get; set; }
    }

    private sealed class SkillJson
    {
        public string Index { get; set; } = string.Empty;

        public string? Name { get; set; }

        public ReferenceJson? AbilityScore { get; set; }

        public List<string>? Desc { get; set; }
    }
}

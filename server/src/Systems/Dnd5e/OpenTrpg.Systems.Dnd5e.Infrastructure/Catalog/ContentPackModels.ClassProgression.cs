using System.Text.Json;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed class PackClassSpellcastingJson
{
    public string? Ability { get; set; }

    public string? Progression { get; set; }

    public Dictionary<string, List<int?>?>? Slots { get; set; }

    public Dictionary<string, int?>? CantripsKnown { get; set; }

    public Dictionary<string, int?>? SpellsKnown { get; set; }

    public string? Preparation { get; set; }

    public bool? Ritual { get; set; }

    public string? Focus { get; set; }

    public Dictionary<string, int?>? MaxSpellLevel { get; set; }

    public string? UsesResource { get; set; }

    public List<int?>? HitPointCost { get; set; }

    public string? PreparedFormula { get; set; }

    public List<string?>? TreatAsRitual { get; set; }
}

internal sealed class PackClassLevelJson
{
    public int? Level { get; set; }

    public int? ProfBonus { get; set; }

    public List<PackFeatureJson?>? Features { get; set; }

    public bool? AbilityScoreImprovement { get; set; }

    public Dictionary<string, JsonElement>? ClassSpecific { get; set; }

    public List<int?>? SpellSlots { get; set; }

    public int? CantripsKnown { get; set; }

    public int? SpellsKnown { get; set; }
}

internal sealed class PackClassResourceJson
{
    public string? Key { get; set; }

    public string? Name { get; set; }

    public Dictionary<string, PackResourceTextsJson?>? Localized { get; set; }

    public JsonElement? Max { get; set; }

    public string? Recharge { get; set; }

    public PackRollOnRestJson? RollOnRest { get; set; }

    public string? Dice { get; set; }

    public Dictionary<string, string?>? DiceByLevel { get; set; }

    public PackRechargeRollJson? RechargeRoll { get; set; }

    public Dictionary<string, string?>? RechargeByLevel { get; set; }

    public string? RechargeText { get; set; }

    public string? Timing { get; set; }

    public List<string?>? Allows { get; set; }

    public PackResourceJson ToResource(JsonElement? max) => new()
    {
        Key = Key,
        Name = Name,
        Localized = Localized,
        Max = max,
        Recharge = Recharge,
        RollOnRest = RollOnRest,
        Dice = Dice,
        DiceByLevel = DiceByLevel,
        RechargeRoll = RechargeRoll,
        RechargeByLevel = RechargeByLevel,
        RechargeText = RechargeText,
        Timing = Timing,
        Allows = Allows,
    };
}

internal sealed class PackFeatJson
{
    public string? Index { get; set; }

    public string? Name { get; set; }

    public Dictionary<string, PackOptionTextsJson?>? Localized { get; set; }

    public string? Trigger { get; set; }

    public PackPrerequisitesJson? Prerequisites { get; set; }

    public string? PrerequisitesText { get; set; }

    public List<string?>? Description { get; set; }

    public PackAbilityIncreaseJson? AbilityIncrease { get; set; }

    public List<PackChoiceModifierJson?>? Modifiers { get; set; }

    public List<PackTriggerJson?>? Triggers { get; set; }

    public List<PackCounterJson?>? Counters { get; set; }

    public List<PackCounterSourceRefJson?>? CounterSources { get; set; }

    public List<PackCounterActionJson?>? CounterActions { get; set; }

    public PackGrantsJson? Grants { get; set; }

    public PackResourceJson? Resource { get; set; }

    public string? Category { get; set; }

    public List<PackLevelChoiceJson?>? Choices { get; set; }

    public bool? CreationOnly { get; set; }

    public bool? Starter { get; set; }

    public bool? Repeatable { get; set; }

    public string? Sound { get; set; }

    public PackProvenanceJson? Provenance { get; set; }
}

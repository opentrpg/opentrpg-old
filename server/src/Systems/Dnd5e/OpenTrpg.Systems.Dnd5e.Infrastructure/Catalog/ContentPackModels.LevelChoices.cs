using System.Text.Json;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed class PackResourceJson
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

    public string? Scale { get; set; }

    public string? Regain { get; set; }

    public PackSpendJson? Spend { get; set; }

    public bool? PlayerRestore { get; set; }
}

internal sealed class PackSpendJson
{
    public string? Max { get; set; }

    public string? OnMiss { get; set; }
}

internal sealed class PackUsesJson
{
    public int? Max { get; set; }

    public string? Recharge { get; set; }

    public string? RechargeText { get; set; }

    public Dictionary<string, PackRechargeTextsJson?>? Localized { get; set; }

    public string? Regain { get; set; }
}

internal sealed class PackRechargeRollJson
{
    public string? Dice { get; set; }

    public int? Min { get; set; }
}

internal sealed class PackRollOnRestJson
{
    public string? Dice { get; set; }

    public int? Count { get; set; }

    public string? Rest { get; set; }
}

internal sealed class PackLevelChoiceJson
{
    public int? Level { get; set; }

    public string? Key { get; set; }

    public string? Name { get; set; }

    public Dictionary<string, PackLevelChoiceTextsJson?>? Localized { get; set; }

    public string? Kind { get; set; }

    public string? SetId { get; set; }

    public int? Choose { get; set; }

    public List<string?>? From { get; set; }

    public PackReplaceJson? Replace { get; set; }

    public bool? Cumulative { get; set; }

    public string? Note { get; set; }

    public PackChoiceFilterJson? Filter { get; set; }

    public string? After { get; set; }

    public List<string?>? AlsoFrom { get; set; }

    public List<string?>? Fixed { get; set; }

    public string? Label { get; set; }

    public PackLinkedToJson? LinkedTo { get; set; }
}

internal sealed class PackLinkedToJson
{
    public string? Choice { get; set; }

    public string? Rule { get; set; }
}

internal sealed class PackReplaceJson
{
    public string? Policy { get; set; }

    public List<int?>? Levels { get; set; }

    public string? Rest { get; set; }

    public int? Count { get; set; }
}

internal sealed class PackChoiceFilterJson
{
    public string? SpellList { get; set; }

    public List<int?>? SpellLevels { get; set; }

    public bool? MaxSpellLevelBySlots { get; set; }

    public string? Source { get; set; }

    public bool? CantripsOnly { get; set; }

    public List<string?>? Schools { get; set; }

    public List<int?>? SchoolsExceptAt { get; set; }

    public List<string?>? WeaponCategories { get; set; }

    public bool? Firearms { get; set; }

    public bool? RitualOnly { get; set; }

    public List<string?>? Tags { get; set; }

    public List<string?>? Tools { get; set; }
}

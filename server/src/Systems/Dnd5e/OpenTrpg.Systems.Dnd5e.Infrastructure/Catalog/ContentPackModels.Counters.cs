namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed class PackCounterJson
{
    public string? Key { get; set; }

    public string? Name { get; set; }

    public Dictionary<string, PackShortNameTextsJson?>? Localized { get; set; }

    public string? Max { get; set; }

    public List<PackCounterSourceJson?>? Sources { get; set; }

    public PackCounterResetJson? Reset { get; set; }

    public List<PackCounterThresholdJson?>? Thresholds { get; set; }
}

internal sealed class PackCounterSourceJson
{
    public string? On { get; set; }
}

internal sealed class PackCounterResetJson
{
    public int? IdleRounds { get; set; }

    public List<string?>? On { get; set; }
}

internal sealed class PackCounterThresholdJson
{
    public int? At { get; set; }

    public int? Until { get; set; }

    public string? Label { get; set; }

    public Dictionary<string, PackThresholdTextsJson?>? Localized { get; set; }

    public List<PackChoiceModifierJson?>? Modifiers { get; set; }

    public List<PackNaturalWeaponJson?>? NaturalWeapons { get; set; }
}

internal sealed class PackCounterSourceRefJson
{
    public string? Counter { get; set; }

    public string? On { get; set; }
}

internal sealed class PackCounterActionJson
{
    public string? Key { get; set; }

    public string? Name { get; set; }

    public Dictionary<string, PackShortNameTextsJson?>? Localized { get; set; }

    public string? Counter { get; set; }

    public string? Add { get; set; }

    public string? Timing { get; set; }

    public PackCounterActionUsesJson? Uses { get; set; }
}

internal sealed class PackCounterActionUsesJson
{
    public string? Max { get; set; }

    public string? Recharge { get; set; }

    public string? RechargeText { get; set; }

    public Dictionary<string, PackRechargeTextsJson?>? Localized { get; set; }

    public string? Regain { get; set; }
}

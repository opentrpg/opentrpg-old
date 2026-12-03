namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed class PackEntitySlotJson
{
    public string? Key { get; set; }

    public string? Name { get; set; }

    public Dictionary<string, PackShortNameTextsJson?>? Localized { get; set; }

    public int? Count { get; set; }

    public PackEntitySlotAllowedJson? Allowed { get; set; }

    public string? WieldAs { get; set; }

    public bool? Proficient { get; set; }

    public List<PackEntityReloadJson?>? Reload { get; set; }
}

internal sealed class PackEntitySlotAllowedJson
{
    public List<string?>? Kinds { get; set; }

    public List<string?>? Categories { get; set; }

    public string? Range { get; set; }
}

internal sealed class PackEntityReloadJson
{
    public string? ActionKind { get; set; }

    public int? Count { get; set; }

    public string? WhenProperty { get; set; }
}

internal sealed class PackEntitySlotLimitJson
{
    public string? Range { get; set; }

    public int? Max { get; set; }
}

internal sealed class PackEntityUpgradeJson
{
    public string? Entity { get; set; }

    public PackEntityStatBlockPatchJson? StatBlock { get; set; }

    public List<PackChoiceModifierJson?>? Modifiers { get; set; }

    public List<PackEntitySeatJson?>? Seats { get; set; }

    public List<PackEntitySlotJson?>? Slots { get; set; }

    public List<PackEntityToggleJson?>? Toggles { get; set; }

    public PackEntityEnhancementJson? InstalledEnhancement { get; set; }

    public PackResourceJson? Resource { get; set; }
}

internal sealed class PackEntityStatBlockPatchJson
{
    public string? Size { get; set; }

    public Dictionary<string, int?>? Speed { get; set; }

    public Dictionary<string, int?>? Abilities { get; set; }

    public Dictionary<string, int?>? Senses { get; set; }

    public List<PackEntityAttackJson?>? Attacks { get; set; }

    public List<string?>? DamageResistances { get; set; }
}

internal sealed class PackEntityToggleJson
{
    public string? Key { get; set; }

    public string? Name { get; set; }

    public Dictionary<string, PackShortNameTextsJson?>? Localized { get; set; }

    public string? Size { get; set; }

    public Dictionary<string, int?>? Speed { get; set; }

    public bool? BlocksEntering { get; set; }
}

internal sealed class PackEntityEnhancementJson
{
    public List<PackChoiceModifierJson?>? Modifiers { get; set; }

    public List<string?>? Properties { get; set; }

    public string? Text { get; set; }

    public Dictionary<string, PackTextTextsJson?>? Localized { get; set; }
}

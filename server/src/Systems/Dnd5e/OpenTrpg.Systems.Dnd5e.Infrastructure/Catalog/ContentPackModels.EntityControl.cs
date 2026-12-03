namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed class PackEntityControlJson
{
    public string? Turn { get; set; }

    public bool? MoveWithoutAction { get; set; }

    public List<string?>? ConvertedActions { get; set; }

    public string? Reaction { get; set; }

    public string? Attacks { get; set; }

    public PackEntityAttackAbilityJson? AttackAbility { get; set; }

    public string? Text { get; set; }

    public Dictionary<string, PackTextTextsJson?>? Localized { get; set; }
}

internal sealed class PackEntityAttackAbilityJson
{
    public string? From { get; set; }

    public List<string?>? Choose { get; set; }
}

internal sealed class PackEntityWithoutPilotJson
{
    public List<string?>? Orders { get; set; }

    public int? FollowMaxDistance { get; set; }

    public string? Text { get; set; }

    public Dictionary<string, PackTextTextsJson?>? Localized { get; set; }
}

internal sealed class PackEntityRepairsJson
{
    public PackEntityQuickRepairJson? Quick { get; set; }

    public PackEntityHitDiceRepairJson? ShortRest { get; set; }

    public string? LongRest { get; set; }
}

internal sealed class PackEntityQuickRepairJson
{
    public string? Time { get; set; }

    public string? SpeedFraction { get; set; }
}

internal sealed class PackEntityHitDiceRepairJson
{
    public string? HitDice { get; set; }

    public string? PerDie { get; set; }
}

internal sealed class PackEntityReplacementJson
{
    public PackEntityCostJson? Cost { get; set; }

    public string? Text { get; set; }

    public Dictionary<string, PackTextTextsJson?>? Localized { get; set; }
}

internal sealed class PackEntityCostJson
{
    public int? Amount { get; set; }

    public string? Currency { get; set; }
}

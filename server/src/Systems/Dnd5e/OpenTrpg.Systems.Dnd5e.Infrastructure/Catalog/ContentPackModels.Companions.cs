namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed class PackCompanionJson
{
    public PackCompanionCreaturesJson? Creatures { get; set; }

    public PackCompanionAbilityChoiceJson? AbilityChoice { get; set; }

    public PackCompanionStatsJson? Stats { get; set; }

    public PackCompanionGrowthJson? Growth { get; set; }

    public PackCompanionGroupJson? Group { get; set; }

    public string? Turn { get; set; }

    public PackCompanionCommandJson? Command { get; set; }

    public List<PackCompanionSharedJson?>? SharedPerRound { get; set; }

    public PackCompanionWithoutOrdersJson? WithoutOrders { get; set; }

    public PackCompanionSpellChannelJson? SpellChannel { get; set; }
}

internal sealed class PackCompanionCreaturesJson
{
    public List<string?>? Indexes { get; set; }

    public PackCompanionFilterJson? Filter { get; set; }
}

internal sealed class PackCompanionFilterJson
{
    public List<string?>? Types { get; set; }

    public double? MaxChallengeRating { get; set; }

    public List<string?>? Sizes { get; set; }
}

internal sealed class PackCompanionAbilityChoiceJson
{
    public string? Key { get; set; }

    public List<string?>? From { get; set; }
}

internal sealed class PackCompanionStatsJson
{
    public string? HitPoints { get; set; }

    public string? ArmorClass { get; set; }

    public string? AttackBonus { get; set; }

    public string? DamageBonus { get; set; }

    public string? Saves { get; set; }

    public string? SaveDc { get; set; }

    public Dictionary<string, string?>? Speed { get; set; }
}

internal sealed class PackCompanionGrowthJson
{
    public string? AbilityImprovements { get; set; }

    public List<PackCompanionArchetypeJson?>? Archetypes { get; set; }

    public Dictionary<string, string?>? FeaturesByLevel { get; set; }

    public Dictionary<string, PackFeaturesTextsJson?>? Localized { get; set; }
}

internal sealed class PackCompanionArchetypeJson
{
    public string? Key { get; set; }

    public string? Name { get; set; }

    public Dictionary<string, PackArchetypeTextsJson?>? Localized { get; set; }

    public Dictionary<string, string?>? FeaturesByLevel { get; set; }
}

internal sealed class PackCompanionGroupJson
{
    public string? MaxCount { get; set; }

    public PackCompanionBudgetJson? ChallengeBudget { get; set; }
}

internal sealed class PackCompanionBudgetJson
{
    public Dictionary<string, double?>? ByLevel { get; set; }

    public string? Scale { get; set; }
}

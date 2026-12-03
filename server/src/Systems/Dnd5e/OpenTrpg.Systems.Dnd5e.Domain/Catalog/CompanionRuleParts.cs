namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed record CompanionCreatureFilter
{
    public IReadOnlyList<string> Types { get; init; } = [CompanionRule.BeastType];

    public double MaxChallengeRating { get; init; } = CompanionRule.MaxChallengeRatingLimit;

    public IReadOnlyList<string> Sizes { get; init; } = [];
}

public sealed record CompanionCreatures
{
    public IReadOnlyList<string> Indexes { get; init; } = [];

    public CompanionCreatureFilter? Filter { get; init; }
}

public sealed record CompanionAbilityChoice(string Key, IReadOnlyList<string> From);

public sealed record CompanionStats
{
    public string? HitPoints { get; init; }

    public string? ArmorClass { get; init; }

    public string? AttackBonus { get; init; }

    public string? DamageBonus { get; init; }

    public string? Saves { get; init; }

    public string? SaveDc { get; init; }

    public IReadOnlyDictionary<string, string> Speed { get; init; } = new Dictionary<string, string>();
}

public sealed record CompanionArchetype(string Key, string Name, IReadOnlyDictionary<int, string> FeaturesByLevel)
{
    public System.Text.Json.Nodes.JsonObject? Localized { get; init; }
}

public sealed record CompanionGrowth
{
    public string? AbilityImprovements { get; init; }

    public IReadOnlyList<CompanionArchetype> Archetypes { get; init; } = [];

    public IReadOnlyDictionary<int, string> FeaturesByLevel { get; init; } = new Dictionary<int, string>();

    public System.Text.Json.Nodes.JsonObject? Localized { get; init; }
}

public sealed record CompanionChallengeBudget(IReadOnlyDictionary<int, double> ByLevel, string? Scale = null);

public sealed record CompanionGroup
{
    public string? MaxCount { get; init; }

    public CompanionChallengeBudget? ChallengeBudget { get; init; }
}

public sealed record CompanionCommand(string Cost, bool OncePerTurn = false);

public sealed record CompanionSharedCounter(string Key, string Label, int Count)
{
    public System.Text.Json.Nodes.JsonObject? Localized { get; init; }
}

public sealed record CompanionWithoutOrders(IReadOnlyList<string> When, string Text)
{
    public System.Text.Json.Nodes.JsonObject? Localized { get; init; }
}

public sealed record CompanionSpellChannel(bool ExcludeTouch, string? Text = null)
{
    public System.Text.Json.Nodes.JsonObject? Localized { get; init; }
}

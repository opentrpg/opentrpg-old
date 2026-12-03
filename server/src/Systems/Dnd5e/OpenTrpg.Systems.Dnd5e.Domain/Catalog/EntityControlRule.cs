namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public static class EntityControlValues
{
    public const string Pilot = "pilot";
    public const string Wait = "wait";
    public const string Follow = "follow";
    public const int TextMaxLength = 500;
    public const int MaxFollowDistance = 1000;

    public static IReadOnlyList<string> ConvertedActions { get; } =
        ["attack", "dash", "disengage", "dodge", "hide", "help", "search", "useObject", "ready"];

    public static IReadOnlyList<string> Orders { get; } = [Wait, Follow];

    public static IReadOnlyList<string> CreatureTypes { get; } =
    [
        "aberration", "beast", "celestial", "construct", "dragon", "elemental", "fey", "fiend", "giant", "humanoid",
        "monstrosity", "ooze", "plant", "undead",
    ];
}

public sealed record EntityAttackAbilityRule
{
    public string From { get; init; } = EntityControlValues.Pilot;

    public IReadOnlyList<string> Choose { get; init; } = [];
}

public sealed record EntityControlRule
{
    public string Turn { get; init; } = EntityControlValues.Pilot;

    public bool MoveWithoutAction { get; init; }

    public IReadOnlyList<string> ConvertedActions { get; init; } = [];

    public string? Reaction { get; init; }

    public string? Attacks { get; init; }

    public EntityAttackAbilityRule? AttackAbility { get; init; }

    public string? Text { get; init; }

    public System.Text.Json.Nodes.JsonObject? Localized { get; init; }
}

public sealed record EntityWithoutPilotRule
{
    public IReadOnlyList<string> Orders { get; init; } = [];

    public int? FollowMaxDistance { get; init; }

    public string? Text { get; init; }

    public System.Text.Json.Nodes.JsonObject? Localized { get; init; }
}

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public static class EntitySlotValues
{
    public const string Weapon = "weapon";
    public const string Martial = "martial";
    public const string Simple = "simple";
    public const string Melee = "melee";
    public const string Ranged = "ranged";
    public const string TwoHanded = "twoHanded";
    public const string LongRest = "longRest";
    public const string ShortOrLongRest = "shortOrLongRest";
    public const string Any = "any";
    public const int MaxCount = 8;
    public const int MaxReloadCount = 10;

    public static IReadOnlyList<string> Kinds { get; } = [Weapon];

    public static IReadOnlyList<string> Categories { get; } = [Martial, Simple];

    public static IReadOnlyList<string> Ranges { get; } = [Melee, Ranged];

    public static IReadOnlyList<string> Windows { get; } = [LongRest, ShortOrLongRest, Any];

    public static IReadOnlyList<string> ReloadActions { get; } = [.. SeatCosts.All.Where(c => c != SeatCosts.None)];

    public static bool WindowOpensOn(string window, bool longRest) =>
        window == ShortOrLongRest || window == Any || (longRest && window == LongRest);
}

public sealed record EntitySlotAllowedRule
{
    public IReadOnlyList<string> Kinds { get; init; } = [EntitySlotValues.Weapon];

    public IReadOnlyList<string> Categories { get; init; } = [];

    public string? Range { get; init; }
}

public sealed record EntityReloadRule
{
    public string ActionKind { get; init; } = SeatCosts.Action;

    public int Count { get; init; } = 1;

    public string? WhenProperty { get; init; }
}

public sealed record EntitySlotRule
{
    public string Key { get; init; } = string.Empty;

    public string? Name { get; init; }

    public System.Text.Json.Nodes.JsonObject? Localized { get; init; }

    public int Count { get; init; } = 1;

    public EntitySlotAllowedRule Allowed { get; init; } = new();

    public string? WieldAs { get; init; }

    public bool Proficient { get; init; }

    public IReadOnlyList<EntityReloadRule> Reload { get; init; } = [];

    public bool TwoHanded => WieldAs == EntitySlotValues.TwoHanded;

    public string Label => Name ?? Key;
}

public sealed record EntitySlotLimitRule
{
    public string Range { get; init; } = EntitySlotValues.Ranged;

    public int Max { get; init; } = 1;
}

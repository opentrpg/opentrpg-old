using System.Text.Json.Serialization;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public enum EntityKind
{
    Vehicle,

    Form,
}

public enum SeatRole
{
    Pilot,

    Passenger,
}

public static class SeatCosts
{
    public const string None = "none";
    public const string HalfMovement = "halfMovement";
    public const string Movement = "movement";
    public const string Action = "action";
    public const string Bonus = "bonus";
    public const string Reaction = "reaction";

    public static IReadOnlyList<string> All { get; } = [None, HalfMovement, Movement, Action, Bonus, Reaction];
}

public sealed record EntityRule
{
    public const string SelfSeat = "self";
    public const string TotalCover = "total";
    public const string FullRestore = "full";

    public static IReadOnlyList<string> HealingExcludedTypes { get; } = ["construct", "undead"];

    public string Key { get; init; } = string.Empty;

    public EntityKind Kind { get; init; }

    public string Name { get; init; } = string.Empty;

    public IReadOnlyList<string> Types { get; init; } = [];

    public EntityStatBlockRule StatBlock { get; init; } = new();

    public IReadOnlyList<EntitySeatRule> Seats { get; init; } = [];

    public IReadOnlyList<EntitySharedDamageRule> SharedDamage { get; init; } = [];

    public EntityFormsRule? Forms { get; init; }

    public EntityRepairsRule Repairs { get; init; } = new();

    public EntityReplacementRule? Replacement { get; init; }

    [JsonIgnore]
    public IReadOnlyList<EntitySeatRule> SeatsOrSelf => Kind == EntityKind.Form
        ? [new EntitySeatRule { Key = SelfSeat, Role = SeatRole.Pilot, Count = 1 }]
        : Seats;

    public EntitySeatRule? Seat(string key) => SeatsOrSelf.FirstOrDefault(s => string.Equals(s.Key, key, StringComparison.Ordinal));

    public static int ApplyFraction(string fraction, int amount)
    {
        var parts = fraction.Split('/', StringSplitOptions.TrimEntries);
        return parts.Length == 2 && int.TryParse(parts[0], out var n) && int.TryParse(parts[1], out var d) && d > 0 && n >= 0 && n <= d
            ? amount * n / d
            : 0;
    }

    public static IReadOnlyList<string> ExcludedFromHealing(IEnumerable<string> types, IEnumerable<string>? affects) =>
        [.. types.Where(t => HealingExcludedTypes.Contains(t, StringComparer.OrdinalIgnoreCase)
            && !(affects ?? []).Contains(t, StringComparer.OrdinalIgnoreCase))];
}

public sealed record EntityStatBlockRule
{
    public string? Size { get; init; }

    public string? ArmorClass { get; init; }

    public string? HitPoints { get; init; }

    public IReadOnlyDictionary<string, int> Speed { get; init; } = new Dictionary<string, int>();
}

public sealed record EntitySeatMove
{
    public string Cost { get; init; } = SeatCosts.None;
}

public sealed record EntitySeatRule
{
    public string Key { get; init; } = string.Empty;

    public SeatRole Role { get; init; }

    public int Count { get; init; } = 1;

    public IReadOnlyList<string> Sizes { get; init; } = [];

    public int? FromLevel { get; init; }

    public EntitySeatMove Enter { get; init; } = new();

    public EntitySeatMove Exit { get; init; } = new();

    public string Cover { get; init; } = "none";

    [JsonIgnore]
    public bool CoverFromOutside => string.Equals(Cover, EntityRule.TotalCover, StringComparison.Ordinal);

    public bool AllowsSize(string size) => Sizes.Count == 0 || Sizes.Contains(size, StringComparer.OrdinalIgnoreCase);

    public bool AvailableAt(int ownerLevel) => FromLevel is not { } level || ownerLevel >= level;
}

public sealed record EntitySharedDamageRule
{
    public SeatRole Role { get; init; }

    public string Fraction { get; init; } = "1/1";

    public int ShareOf(int amount) => EntityRule.ApplyFraction(Fraction, amount);
}

public sealed record EntityFormsRule
{
    public IReadOnlyList<string> CreatureIndexes { get; init; } = [];
}

public sealed record EntityQuickRepairRule
{
    public string Time { get; init; } = string.Empty;

    public string SpeedFraction { get; init; } = "1/2";
}

public sealed record EntityHitDiceRepairRule
{
    public string HitDice { get; init; } = "owner";

    public string PerDie { get; init; } = "die";
}

public sealed record EntityRepairsRule
{
    public EntityQuickRepairRule? Quick { get; init; }

    public EntityHitDiceRepairRule? ShortRest { get; init; }

    public string LongRest { get; init; } = EntityRule.FullRestore;
}

public sealed record EntityCost
{
    public int Amount { get; init; }

    public string Currency { get; init; } = string.Empty;
}

public sealed record EntityReplacementRule
{
    public EntityCost Cost { get; init; } = new();

    public string? Text { get; init; }
}

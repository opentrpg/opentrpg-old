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

    public System.Text.Json.Nodes.JsonObject? Localized { get; init; }

    [JsonIgnore]
    public string? TextSource { get; init; }

    public IReadOnlyList<string> Types { get; init; } = [];

    public EntityStatBlockRule StatBlock { get; init; } = new();

    public IReadOnlyList<EntitySeatRule> Seats { get; init; } = [];

    public IReadOnlyList<EntitySharedDamageRule> SharedDamage { get; init; } = [];

    public EntityFormsRule? Forms { get; init; }

    public EntityRepairsRule Repairs { get; init; } = new();

    public EntityReplacementRule? Replacement { get; init; }

    public EntityInsideRule? WhileInside { get; init; }

    public EntityControlRule? Control { get; init; }

    public EntityWithoutPilotRule? WithoutPilot { get; init; }

    public IReadOnlyList<EntitySlotRule> Slots { get; init; } = [];

    public IReadOnlyList<EntitySlotLimitRule> SlotLimits { get; init; } = [];

    public string ChangeWindow { get; init; } = EntitySlotValues.LongRest;

    [JsonIgnore]
    public IReadOnlyList<AppliedEntityUpgrade> Upgrades { get; init; } = [];

    [JsonIgnore]
    public IReadOnlyList<EntityToggleRule> Toggles { get; init; } = [];

    [JsonIgnore]
    public IReadOnlyList<string> TogglesOn { get; init; } = [];

    [JsonIgnore]
    public IReadOnlyList<EntityLabelledModifier> UpgradeModifiers { get; init; } = [];

    [JsonIgnore]
    public IReadOnlyList<EntityArmorClassPart> ArmorClassParts { get; init; } = [];

    [JsonIgnore]
    public bool BlocksEntering => Toggles.Any(t => t.BlocksEntering && TogglesOn.Contains(t.Key, StringComparer.Ordinal));

    public EntitySlotRule? Slot(string key) => Slots.FirstOrDefault(s => string.Equals(s.Key, key, StringComparison.Ordinal));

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

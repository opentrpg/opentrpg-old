using System.Text.Json.Serialization;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed record EntityStatBlockRule
{
    public string? Size { get; init; }

    public string? ArmorClass { get; init; }

    public string? HitPoints { get; init; }

    public IReadOnlyDictionary<string, int> Speed { get; init; } = new Dictionary<string, int>();

    public IReadOnlyDictionary<string, int> Abilities { get; init; } = new Dictionary<string, int>();

    public IReadOnlyList<string> DamageResistances { get; init; } = [];

    public IReadOnlyList<string> DamageImmunities { get; init; } = [];

    public IReadOnlyList<string> ConditionImmunities { get; init; } = [];

    public IReadOnlyDictionary<string, int> Senses { get; init; } = new Dictionary<string, int>();

    public IReadOnlyList<EntityAttackRule> Attacks { get; init; } = [];
}

public sealed record EntityDamageRule(string Dice, string? Type);

public sealed record EntityAttackRule
{
    public string Name { get; init; } = string.Empty;

    public System.Text.Json.Nodes.JsonObject? Localized { get; init; }

    public string? Range { get; init; }

    public IReadOnlyList<EntityDamageRule> Damage { get; init; } = [];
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

    public EntityInsideRule? WhileInside { get; init; }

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

    public System.Text.Json.Nodes.JsonObject? Localized { get; init; }
}

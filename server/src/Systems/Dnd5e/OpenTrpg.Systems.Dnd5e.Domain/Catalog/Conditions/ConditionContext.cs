using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public enum AttackRange
{
    Melee,
    Ranged,
}

public enum AttackWith
{
    Weapon,
    Spell,
    Unarmed,
    Natural,
}

public enum WeaponCategory
{
    Simple,
    Martial,
    Exotic,
}

public enum WeaponGrip
{
    OneHanded,
    TwoHanded,
}

public enum ArmorWeight
{
    None,
    Light,
    Medium,
    Heavy,
}

public sealed record ConditionSheetFacts
{
    public ArmorWeight? Armor { get; init; } = ArmorWeight.None;

    public string? ArmorIndex { get; init; }

    public bool Shield { get; init; }

    public IReadOnlySet<string> States { get; init; } = new HashSet<string>();

    public IReadOnlySet<string> Conditions { get; init; } = new HashSet<string>();

    public IReadOnlyDictionary<string, int> Resources { get; init; } = new Dictionary<string, int>();

    public IReadOnlyDictionary<string, int> Counters { get; init; } = new Dictionary<string, int>();

    public EntityOccupancyFacts? Occupancy { get; init; }

    public static ConditionSheetFacts Of(Dnd5eCharacter character, EquippedGear gear)
    {
        ArgumentNullException.ThrowIfNull(character);
        ArgumentNullException.ThrowIfNull(gear);
        return new ConditionSheetFacts
        {
            Armor = gear.WearsArmor ? WeightOf(gear.ArmorSubcategory) : ArmorWeight.None,
            ArmorIndex = gear.WearsArmor ? gear.ArmorIndex : null,
            Shield = gear.HasShield,
            States = character.States.Select(s => s.Key).ToHashSet(StringComparer.Ordinal),
            Conditions = character.Conditions.Select(c => c.Index).ToHashSet(StringComparer.Ordinal),
            Resources = character.Resources
                .Where(r => r.Key is not null)
                .GroupBy(r => r.Key!, StringComparer.Ordinal)
                .ToDictionary(g => g.Key, g => g.Max(r => r.Remaining), StringComparer.Ordinal),
            Counters = character.Counters.ToDictionary(c => c.Key, c => c.Value, StringComparer.Ordinal),
        };
    }

    public static ArmorWeight? WeightOf(string? subcategory)
    {
        var first = (subcategory ?? string.Empty).Trim().Split(' ', 2)[0];
        return Enum.TryParse<ArmorWeight>(first, ignoreCase: true, out var weight) && weight != ArmorWeight.None ? weight : null;
    }
}

public sealed record ConditionAttackFacts(AttackRange? Range, AttackWith With)
{
    public IReadOnlySet<string> Properties { get; init; } = new HashSet<string>();

    public WeaponCategory? Category { get; init; }

    public WeaponGrip? Grip { get; init; }

    public bool OtherWeapon { get; init; }

    public string? Ability { get; init; }

    public bool OffHand { get; init; }

    public bool Cantrip { get; init; }

    public string? Mode { get; init; }

    public static WeaponCategory? CategoryOf(string? subcategory)
    {
        var first = (subcategory ?? string.Empty).Trim().Split(' ', 2)[0];
        return Enum.TryParse<WeaponCategory>(first, ignoreCase: true, out var category) && Enum.IsDefined(category) ? category : null;
    }
}

public sealed record ConditionContext
{
    public static ConditionContext Empty { get; } = new();

    public ConditionSheetFacts Sheet { get; init; } = new();

    public ConditionAttackFacts? Attack { get; init; }

    public IReadOnlyDictionary<string, object> Extras { get; init; } = new Dictionary<string, object>();

    public ConditionContext WithAttack(ConditionAttackFacts attack) => this with { Attack = attack };
}

public static class ConditionEvaluator
{
    public static bool Holds(Condition? condition, ConditionContext? context)
    {
        if (condition is null)
        {
            return true;
        }

        var facts = context ?? ConditionContext.Empty;
        return condition.Node switch
        {
            ConditionNode.All => condition.Entries.All(e => Holds(e, facts)),
            ConditionNode.Any => condition.Entries.Any(e => Holds(e, facts)),
            ConditionNode.Not => !Holds(condition.Entries[0], facts),
            _ => ConditionAtoms.TryGet(condition.Atom!, out var atom)
                && atom.Scope is not (ConditionScope.TargetRoll or ConditionScope.SlotSpent)
                && atom.Evaluate(condition.Value, facts),
        };
    }
}

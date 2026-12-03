namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public static class EntityMergeValues
{
    public const string Entity = "entity";
    public const string Owner = "owner";
    public const string Best = "best";
    public const string Both = "both";
    public const string Suspend = "suspend";
    public const string Keep = "keep";

    public const string ArmorClass = "armorClass";
    public const string HitPoints = "hitPoints";
    public const string Speed = "speed";
    public const string Size = "size";
    public const string Abilities = "abilities";
    public const string SavingThrows = "savingThrows";
    public const string Skills = "skills";
    public const string Resistances = "resistances";
    public const string Attacks = "attacks";
    public const string Spellcasting = "spellcasting";

    public static IReadOnlyDictionary<string, IReadOnlyList<string>> Allowed { get; } = new Dictionary<string, IReadOnlyList<string>>(StringComparer.Ordinal)
    {
        [ArmorClass] = [Entity, Owner, Best],
        [HitPoints] = [Entity, Owner],
        [Speed] = [Entity, Owner, Best],
        [Size] = [Entity, Owner],
        [Abilities] = [Entity, Owner, Best],
        [SavingThrows] = [Entity, Owner, Best],
        [Skills] = [Entity, Owner, Best],
        [Resistances] = [Entity, Owner, Both],
        [Attacks] = [Entity, Owner, Both],
        [Spellcasting] = [Keep, Suspend],
    };
}

public sealed record EntityMergeRule
{
    public string? ArmorClass { get; init; }

    public string? HitPoints { get; init; }

    public string? Speed { get; init; }

    public string? Size { get; init; }

    public IReadOnlyDictionary<string, string> Abilities { get; init; } = new Dictionary<string, string>();

    public string? SavingThrows { get; init; }

    public string? Skills { get; init; }

    public string? Resistances { get; init; }

    public string? Attacks { get; init; }

    public string? Spellcasting { get; init; }

    public string Ability(string ability) => Abilities.GetValueOrDefault(ability) ?? EntityMergeValues.Owner;

    public EntityMergeRule Over(EntityMergeRule defaults) => new()
    {
        ArmorClass = ArmorClass ?? defaults.ArmorClass,
        HitPoints = HitPoints ?? defaults.HitPoints,
        Speed = Speed ?? defaults.Speed,
        Size = Size ?? defaults.Size,
        Abilities = Characters.Abilities.All.ToDictionary(a => a, a => Abilities.GetValueOrDefault(a) ?? defaults.Ability(a), StringComparer.Ordinal),
        SavingThrows = SavingThrows ?? defaults.SavingThrows,
        Skills = Skills ?? defaults.Skills,
        Resistances = Resistances ?? defaults.Resistances,
        Attacks = Attacks ?? defaults.Attacks,
        Spellcasting = Spellcasting ?? defaults.Spellcasting,
    };

    public static EntityMergeRule Defaults(EntityKind kind, SeatRole role)
    {
        const string e = EntityMergeValues.Entity;
        const string o = EntityMergeValues.Owner;
        if (role == SeatRole.Passenger)
        {
            return new EntityMergeRule
            {
                ArmorClass = o, HitPoints = o, Speed = o, Size = o, SavingThrows = o, Skills = o,
                Resistances = o, Attacks = o, Spellcasting = EntityMergeValues.Keep,
            };
        }

        var form = kind == EntityKind.Form;
        return new EntityMergeRule
        {
            ArmorClass = e, HitPoints = e, Speed = e, Size = e,
            Abilities = form ? new Dictionary<string, string> { [Characters.Abilities.Str] = e, [Characters.Abilities.Dex] = e, [Characters.Abilities.Con] = e } : new Dictionary<string, string>(),
            SavingThrows = form ? EntityMergeValues.Best : o,
            Skills = form ? EntityMergeValues.Best : o,
            Resistances = EntityMergeValues.Both,
            Attacks = e,
            Spellcasting = form ? EntityMergeValues.Suspend : EntityMergeValues.Keep,
        };
    }
}

public sealed record EntitySuspendRule
{
    public IReadOnlyList<string> Features { get; init; } = [];

    public IReadOnlyList<string> ModifierKinds { get; init; } = [];

    public bool Armor { get; init; }

    public bool IsEmpty => Features.Count == 0 && ModifierKinds.Count == 0 && !Armor;
}

public sealed record EntityInsideRule
{
    public EntityMergeRule? Merge { get; init; }

    public EntitySuspendRule? Suspend { get; init; }

    public IReadOnlyList<ChoiceModifier> Modifiers { get; init; } = [];
}

public sealed record EntityInside(EntityMergeRule Merge, EntitySuspendRule Suspend, IReadOnlyList<ChoiceModifier> Modifiers)
{
    public IReadOnlyList<EntityLabelledModifier> Upgrades { get; init; } = [];

    public static EntityInside For(EntityRule rule, EntitySeatRule seat)
    {
        ArgumentNullException.ThrowIfNull(rule);
        ArgumentNullException.ThrowIfNull(seat);
        var own = rule.Kind == EntityKind.Form ? rule.WhileInside : seat.WhileInside;
        var merge = (own?.Merge ?? new EntityMergeRule()).Over(EntityMergeRule.Defaults(rule.Kind, seat.Role));
        return new EntityInside(merge, own?.Suspend ?? new EntitySuspendRule(), own?.Modifiers ?? [])
        {
            Upgrades = seat.Role == SeatRole.Pilot ? rule.UpgradeModifiers : [],
        };
    }
}

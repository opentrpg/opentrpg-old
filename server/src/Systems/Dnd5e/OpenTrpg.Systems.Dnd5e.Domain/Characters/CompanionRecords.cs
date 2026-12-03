using OpenTrpg.Core.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed record CompanionDamage(string Dice, string? Type);

public sealed record CompanionSave(int Dc, string Ability);

public sealed record CompanionRechargeRoll(string Dice, int Min);

public sealed record CompanionUsage(int? Max, string? Recharge, CompanionRechargeRoll? RechargeRoll);

public sealed record CompanionBeastAction(string Name, string Description, int? AttackBonus, IReadOnlyList<CompanionDamage> Damage, bool IsMultiattack)
{
    public CompanionSave? Save { get; init; }

    public CompanionUsage? Usage { get; init; }
}

public sealed record CompanionBeast(
    string Index,
    string Name,
    string Size,
    double ChallengeRating,
    int ArmorClass,
    int HitPoints,
    IReadOnlyDictionary<string, int> SavingThrows,
    IReadOnlyDictionary<string, int> Skills,
    IReadOnlyList<CompanionBeastAction> Actions)
{
    public IReadOnlyDictionary<string, int> Abilities { get; init; } = new Dictionary<string, int>();

    public IReadOnlyDictionary<string, int> Speeds { get; init; } = new Dictionary<string, int>();

    public int ProficiencyBonus { get; init; } = 2;

    public int HitDie { get; init; } = 8;

    public int HitDiceCount { get; init; }

    public int Modifier(string ability) => Rules.AbilityRules.Modifier(Abilities.GetValueOrDefault(ability, 10));
}

public sealed record CompanionHitDiceRoll(bool Roll, int? Rolled, int? RolledCount);

public sealed record CompanionHitDice(string Text, int Count, int Max, bool Pending);

public sealed record CompanionAttack(
    string Name,
    string Description,
    ValueBreakdown? AttackBonus,
    IReadOnlyList<CompanionDamage> Damage,
    ValueBreakdown? DamageBonus,
    bool IsMultiattack)
{
    public CompanionSave? Save { get; init; }

    public CompanionUsage? Usage { get; init; }
}

public sealed record CompanionStatBlock(
    ValueBreakdown ArmorClass,
    ValueBreakdown HitPointsMax,
    IReadOnlyDictionary<string, ValueBreakdown> SavingThrows,
    IReadOnlyDictionary<string, ValueBreakdown> Skills,
    IReadOnlyList<CompanionAttack> Attacks)
{
    public IReadOnlyDictionary<string, int> Abilities { get; init; } = new Dictionary<string, int>();

    public IReadOnlyDictionary<string, ValueBreakdown> Speeds { get; init; } = new Dictionary<string, ValueBreakdown>();

    public ValueBreakdown? SaveDc { get; init; }

    public CompanionHitDice? HitDice { get; init; }
}

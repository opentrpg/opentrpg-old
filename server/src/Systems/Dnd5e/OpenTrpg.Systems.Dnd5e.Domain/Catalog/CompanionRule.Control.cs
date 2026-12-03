namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed partial record CompanionRule
{
    public const string OwnerTurn = "ownerTurn";
    public const string BeforeOrAfterOwner = "beforeOrAfterOwner";
    public const string CostNone = "none";
    public const string CostBonusAction = "bonusAction";
    public const string CostOwnerActionForReactionAttack = "ownerActionForReactionAttack";
    public const string OwnerIncapacitated = "ownerIncapacitated";
    public const string OwnerAbsent = "ownerAbsent";
    public const int MaxSharedCounters = 5;
    public const int MaxSharedCount = 20;

    public static IReadOnlyList<string> Turns { get; } = [OwnerTurn, BeforeOrAfterOwner];

    public static IReadOnlyList<string> CommandCosts { get; } = [CostNone, CostBonusAction, CostOwnerActionForReactionAttack];

    public static IReadOnlyList<string> WithoutOrdersWhen { get; } = [OwnerIncapacitated, OwnerAbsent];

    public static IReadOnlyList<string> IncapacitatingConditions { get; } = ["incapacitated", "paralyzed", "petrified", "stunned", "unconscious"];

    public string? Turn { get; init; }

    public CompanionCommand? Command { get; init; }

    public IReadOnlyList<CompanionSharedCounter> SharedPerRound { get; init; } = [];

    public CompanionWithoutOrders? WithoutOrders { get; init; }

    public CompanionSpellChannel? SpellChannel { get; init; }

    public static bool IsIncapacitated(int hitPointsCurrent, IEnumerable<string> conditions) =>
        hitPointsCurrent <= 0 || conditions.Any(c => IncapacitatingConditions.Contains(c, StringComparer.OrdinalIgnoreCase));

    public bool WithoutOrdersActive(int hitPointsCurrent, IEnumerable<string> conditions) =>
        WithoutOrders is { } rule && rule.When.Contains(OwnerIncapacitated, StringComparer.Ordinal) && IsIncapacitated(hitPointsCurrent, conditions);
}

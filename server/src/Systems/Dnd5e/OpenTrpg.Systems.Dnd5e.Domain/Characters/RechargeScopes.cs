using OpenTrpg.Core.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public static class RechargeScopes
{
    public static IReadOnlySet<RechargeKind> TurnStart { get; } = new HashSet<RechargeKind> { RechargeKind.TurnStart };

    public static IReadOnlySet<RechargeKind> RoundStart { get; } = new HashSet<RechargeKind> { RechargeKind.RoundStart };

    public static IReadOnlySet<RechargeKind> Initiative { get; } =
        new HashSet<RechargeKind> { RechargeKind.Initiative, RechargeKind.RoundStart, RechargeKind.TurnStart };

    public static IReadOnlySet<RechargeKind> Scene { get; } = new HashSet<RechargeKind>(Initiative) { RechargeKind.Scene };

    public static IReadOnlySet<RechargeKind> ShortRest { get; } = new HashSet<RechargeKind>(Scene) { RechargeKind.ShortRest };

    public static IReadOnlySet<RechargeKind> LongRest { get; } = new HashSet<RechargeKind>(ShortRest) { RechargeKind.LongRest };

    public static IReadOnlySet<RechargeKind> NewDay { get; } = new HashSet<RechargeKind> { RechargeKind.Dawn, RechargeKind.Day };

    public static IReadOnlySet<RechargeKind> Session { get; } = new HashSet<RechargeKind> { RechargeKind.Session };

    public static IReadOnlySet<RechargeKind> For(RechargeKind trigger) => trigger switch
    {
        RechargeKind.ShortRest => ShortRest,
        RechargeKind.LongRest => LongRest,
        RechargeKind.Dawn or RechargeKind.Day => NewDay,
        RechargeKind.Scene => Scene,
        RechargeKind.Session => Session,
        RechargeKind.Initiative => Initiative,
        RechargeKind.TurnStart => TurnStart,
        RechargeKind.RoundStart => RoundStart,
        _ => new HashSet<RechargeKind>(),
    };

    public static bool IsAutomatic(RechargeKind kind) => kind is not (RechargeKind.Never or RechargeKind.Custom);
}

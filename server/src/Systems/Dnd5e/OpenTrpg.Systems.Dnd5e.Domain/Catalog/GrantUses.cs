using System.Text.Json.Nodes;
using OpenTrpg.Core.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed record GrantUses(int Max, RechargeKind Recharge)
{
    public const int MinMax = 1;
    public const int MaxMax = 20;
    public const int RechargeTextMaxLength = 200;

    public string? RechargeText { get; init; }

    public string? Regain { get; init; }

    public JsonObject? Localized { get; init; }
}

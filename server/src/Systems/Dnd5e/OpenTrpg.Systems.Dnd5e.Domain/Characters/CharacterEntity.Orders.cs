using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed partial class CharacterEntity
{
    public const int OrderMaxLength = 16;

    public string? Order { get; private set; }

    public int? OrderDistance { get; private set; }

    public void SetOrder(EntityRule rule, string order, int? distance, DateTimeOffset now)
    {
        ArgumentNullException.ThrowIfNull(rule);
        var orders = rule.WithoutPilot?.Orders ?? [];
        if (IsForm || !orders.Contains(order, StringComparer.Ordinal))
        {
            throw DomainException.RuleViolation(string.Format(Strings.SheetEntityOrderUnknown, Name, string.Join(", ", orders)));
        }

        int? feet = null;
        if (order == EntityControlValues.Follow)
        {
            var max = rule.WithoutPilot!.FollowMaxDistance ?? EntityControlValues.MaxFollowDistance;
            feet = distance ?? max;
            if (feet < 0 || feet > max)
            {
                throw DomainException.RuleViolation(string.Format(Strings.SheetEntityOrderDistance, max));
            }
        }

        Order = order;
        OrderDistance = feet;
        UpdatedAt = now;
    }
}

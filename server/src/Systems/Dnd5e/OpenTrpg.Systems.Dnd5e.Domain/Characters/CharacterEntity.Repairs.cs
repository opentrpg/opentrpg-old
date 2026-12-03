using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed partial class CharacterEntity
{
    public void StartQuickRepair(EntityRule rule, DateTimeOffset now)
    {
        ArgumentNullException.ThrowIfNull(rule);
        EnsureNotLost();
        if (rule.Repairs.Quick is null)
        {
            throw DomainException.Conflict(string.Format(Strings.SheetEntityNoQuickRepair, Name));
        }

        if (Status != EntityStatus.Inactive)
        {
            throw DomainException.Conflict(string.Format(Strings.SheetEntityNotInactive, Name));
        }

        QuickRepair = true;
        UpdatedAt = now;
    }

    public void MarkLost(DateTimeOffset now)
    {
        if (IsForm)
        {
            throw DomainException.Conflict(Strings.SheetEntityFormCannotBeLost);
        }

        Status = EntityStatus.Lost;
        HitPointsCurrent = 0;
        TemporaryHitPoints = 0;
        QuickRepair = false;
        UpdatedAt = now;
    }

    public void Replace(int maxHp, DateTimeOffset now)
    {
        if (Status != EntityStatus.Lost)
        {
            throw DomainException.Conflict(string.Format(Strings.SheetEntityNotLost, Name));
        }

        Status = EntityStatus.Active;
        RestoreFull(maxHp, now);
    }

    public IReadOnlyDictionary<string, int> Speeds(EntityRule rule)
    {
        ArgumentNullException.ThrowIfNull(rule);
        return rule.StatBlock.Speed.ToDictionary(
            s => s.Key,
            s => Status switch
            {
                EntityStatus.Active => s.Value,
                EntityStatus.Inactive when QuickRepair && rule.Repairs.Quick is { } quick =>
                    EntityRule.ApplyFraction(quick.SpeedFraction, s.Value) / 5 * 5,
                _ => 0,
            },
            StringComparer.Ordinal);
    }
}

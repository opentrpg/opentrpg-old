using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Rules;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed partial class Dnd5eCharacter
{
    public bool StartItemUses(Guid itemId, GrantUses uses, DateTimeOffset now)
    {
        ArgumentNullException.ThrowIfNull(uses);
        var item = Character.FindItem(itemId);
        if (item.Uses is not null)
        {
            return false;
        }

        if (!item.HasCharges)
        {
            Character.RestoreItemCharges(item.Id, uses.Max, uses.Max, now);
        }

        Character.SetItemSystemState(item.Id, item.WithUses(uses), now);
        return true;
    }

    private int RechargeItems(IReadOnlySet<RechargeKind> kinds, DateTimeOffset now, IDiceRoller dice)
    {
        var recharged = Items
            .Where(i => i.Uses is { } uses && kinds.Contains(uses.Recharge) && i.ChargesMax is { } max && i.Charges != max)
            .ToList();
        foreach (var item in recharged)
        {
            var max = item.ChargesMax!.Value;
            var charges = Math.Min(max, (item.Charges ?? 0) + ResourceRegain.Amount(item.Uses!.Regain, max, dice));
            Character.RestoreItemCharges(item.Id, charges, max, now);
        }

        return recharged.Count;
    }
}

using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Domain.Resources;

namespace OpenTrpg.Core.Domain.Characters;

public sealed partial class Character : EntityBase
{
    public CharacterItem UpdateItem(Guid itemId, ItemUpdate update, ItemTraits traits, DateTimeOffset now)
    {
        ArgumentNullException.ThrowIfNull(update);
        ArgumentNullException.ThrowIfNull(traits);

        var item = FindItem(itemId);
        if (update.Equipped == true && !item.Equipped && traits.EquipProblem is { } problem)
        {
            throw DomainException.RuleViolation(problem);
        }

        if (update.SetNotes && update.Notes?.Trim() is { Length: > ItemLimits.NotesMaxLength })
        {
            throw DomainException.RuleViolation(string.Format(Strings.ReleaseNotesTooLong, ItemLimits.NotesMaxLength));
        }

        if (update.SetCharges && update.Charges is { } charges && (charges < 0 || charges > (item.ChargesMax ?? ItemLimits.MaxCharges)))
        {
            throw DomainException.RuleViolation(string.Format(Strings.ChargesRange, item.ChargesMax ?? ItemLimits.MaxCharges));
        }

        if (update.Equipped is { } equipped && equipped != item.Equipped)
        {
            if (equipped && traits.SlotOf(item) is { } slot)
            {
                foreach (var other in _items.Where(i => i.Id != item.Id && i.Equipped && traits.SlotOf(i) == slot))
                {
                    other.SetEquipped(false, now);
                }
            }

            item.SetEquipped(equipped, now);
        }

        if (update.SetNotes)
        {
            item.SetNotes(update.Notes, now);
        }

        if (update.SortOrder is { } sortOrder)
        {
            item.SetSortOrder(sortOrder, now);
        }

        if (update.SetCharges)
        {
            item.SetCharges(update.Charges, now);
        }

        Touch(now);
        return item;
    }

    public CharacterItem SetItemSystemState(Guid itemId, string systemStateJson, DateTimeOffset now)
    {
        var item = FindItem(itemId);
        item.SetSystemState(systemStateJson, now);
        Touch(now);
        return item;
    }

    public CharacterItem RestoreItemCharges(Guid itemId, int charges, int chargesMax, DateTimeOffset now)
    {
        var item = FindItem(itemId);
        item.RestoreCharges(charges, chargesMax, now);
        Touch(now);
        return item;
    }

    public CharacterItem? UseItem(Guid itemId, int amount, bool consumable, DateTimeOffset now)
    {
        if (amount < 1)
        {
            throw DomainException.RuleViolation(Strings.CharacterQuantityAtLeastOne);
        }

        var item = FindItem(itemId);
        if (item.HasCharges)
        {
            item.SpendCharges(amount, now);
            Touch(now);
            return item;
        }

        if (!consumable)
        {
            throw DomainException.RuleViolation(Strings.CharacterItemNotConsumable);
        }

        item.RemoveQuantity(amount, now);
        Touch(now);
        if (item.Quantity > 0)
        {
            return item;
        }

        _items.Remove(item);
        return null;
    }
}

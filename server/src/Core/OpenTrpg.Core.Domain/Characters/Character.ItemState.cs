using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Domain.Resources;

namespace OpenTrpg.Core.Domain.Characters;

public sealed partial class Character : EntityBase
{
    public CharacterItem UpdateItem(Guid itemId, ItemUpdate update, Func<CharacterItem, EffectiveItem> resolve, ItemTraits traits, DateTimeOffset now)
    {
        ArgumentNullException.ThrowIfNull(update);
        ArgumentNullException.ThrowIfNull(resolve);
        ArgumentNullException.ThrowIfNull(traits);

        var item = FindItem(itemId);
        var effective = resolve(item);
        if (update.Equipped == true && !item.Equipped && !traits.Equippable)
        {
            throw DomainException.RuleViolation(Strings.CharacterItemNotEquippable);
        }

        CharacterItem? released = null;
        if (update.ReplaceAttunedItemId is { } replaceId)
        {
            if (update.Attuned != true)
            {
                throw DomainException.RuleViolation(Strings.CharacterAttuneDropOnlyWhenAttuning);
            }

            released = FindItem(replaceId);
            if (!released.Attuned || released.Id == item.Id)
            {
                throw DomainException.RuleViolation(Strings.CharacterAttuneDropNotAttuned);
            }
        }

        if (update.Attuned == true && !item.Attuned)
        {
            if (!traits.RequiresAttunement)
            {
                throw DomainException.RuleViolation(Strings.CharacterItemNoAttunement);
            }

            if (AttunedCount - (released is null ? 0 : 1) >= ItemLimits.MaxAttunedItems)
            {
                throw DomainException.Conflict(
                    string.Format(Strings.CharacterAttunementLimit, ItemLimits.MaxAttunedItems),
                    ItemLimits.AttunementLimitCode);
            }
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
            if (equipped && effective.Category is ItemCategory.Armor or ItemCategory.Shield)
            {
                foreach (var other in _items.Where(i => i.Id != item.Id && i.Equipped && resolve(i).Category == effective.Category))
                {
                    other.SetEquipped(false, now);
                }
            }

            item.SetEquipped(equipped, now);
        }

        if (released is not null && !item.Attuned)
        {
            released.SetAttuned(false, now);
        }

        if (update.Attuned is { } attuned && attuned != item.Attuned)
        {
            item.SetAttuned(attuned, now);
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

    public CharacterItem? UseItem(Guid itemId, int amount, EffectiveItem effective, DateTimeOffset now)
    {
        ArgumentNullException.ThrowIfNull(effective);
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

        if (!effective.IsConsumable)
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

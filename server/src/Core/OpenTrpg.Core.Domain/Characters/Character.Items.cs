using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Domain.Resources;

namespace OpenTrpg.Core.Domain.Characters;

public sealed partial class Character : EntityBase
{
    public CharacterItem FindItem(Guid itemId) =>
        _items.FirstOrDefault(i => i.Id == itemId) ?? throw DomainException.NotFound(Strings.CharacterItemNotInInventory);

    public CharacterItem AddItem(Guid? templateId, ItemOverrides overrides, int quantity, EffectiveItem effective, DateTimeOffset now)
    {
        ArgumentNullException.ThrowIfNull(overrides);
        ArgumentNullException.ThrowIfNull(effective);
        ValidateQuantity(quantity);
        var normalized = overrides.Normalize();
        if (templateId is null && normalized.Name is null)
        {
            throw DomainException.RuleViolation(Strings.ItemWithoutTemplateNeedsName);
        }

        var stack = effective.IsStackable ? _items.FirstOrDefault(i => i.CanStackWith(templateId, normalized)) : null;
        if (stack is not null)
        {
            stack.AddQuantity(quantity, now);
            Touch(now);
            return stack;
        }

        var sortOrder = _items.Count == 0 ? 0 : _items.Max(i => i.SortOrder) + 1;
        var item = CharacterItem.Create(Id, CampaignId, templateId, normalized, quantity, sortOrder, now);
        _items.Add(item);
        Touch(now);
        return item;
    }

    public CharacterItem ReceiveItem(
        Guid? templateId,
        ItemOverrides overrides,
        int quantity,
        EffectiveItem effective,
        int? charges,
        int? chargesMax,
        DateTimeOffset now)
    {
        if (charges is null || chargesMax is null)
        {
            return AddItem(templateId, overrides, quantity, effective, now);
        }

        ArgumentNullException.ThrowIfNull(overrides);
        ArgumentNullException.ThrowIfNull(effective);
        ValidateQuantity(quantity);
        var normalized = overrides.Normalize();
        if (templateId is null && normalized.Name is null)
        {
            throw DomainException.RuleViolation(Strings.ItemWithoutTemplateNeedsName);
        }

        var sortOrder = _items.Count == 0 ? 0 : _items.Max(i => i.SortOrder) + 1;
        var item = CharacterItem.Create(Id, CampaignId, templateId, normalized, quantity, sortOrder, now);
        item.RestoreCharges(charges.Value, chargesMax.Value, now);
        _items.Add(item);
        Touch(now);
        return item;
    }

    public void RemoveItem(Guid itemId, int? quantity, DateTimeOffset now)
    {
        var item = FindItem(itemId);
        var amount = quantity ?? item.Quantity;
        ValidateQuantity(amount);
        item.RemoveQuantity(amount, now);
        if (item.Quantity == 0)
        {
            _items.Remove(item);
        }

        Touch(now);
    }
}

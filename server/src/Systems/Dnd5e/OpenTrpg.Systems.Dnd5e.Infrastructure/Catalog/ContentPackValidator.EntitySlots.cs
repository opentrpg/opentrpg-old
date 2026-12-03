using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private const int EntityReloadPropertyMaxLength = 100;

    private List<EntitySlotRule> EntitySlotRows(string path, List<PackEntitySlotJson?>? rows)
    {
        var slots = new List<EntitySlotRule>();
        ForEach(path, rows, (slotPath, slot) =>
        {
            var key = Reference($"{slotPath}.key", slot.Key);
            if (key is null)
            {
                AddError($"{slotPath}.key", Strings.PackRequiredField);
            }
            else if (slots.Any(s => s.Key == key))
            {
                AddError($"{slotPath}.key", string.Format(Strings.PackEntitySlotDuplicate, key));
            }

            var wieldAs = slot.WieldAs?.Trim();
            if (wieldAs is not null && wieldAs != EntitySlotValues.TwoHanded)
            {
                AddError($"{slotPath}.wieldAs", OneOf(EntitySlotValues.TwoHanded));
            }

            slots.Add(new EntitySlotRule
            {
                Key = key ?? string.Empty,
                Name = NullableText($"{slotPath}.name", slot.Name, CharacterEntity.NameMaxLength),
                Localized = Nested(slotPath, slot, slot.Localized),
                Count = RequiredInt($"{slotPath}.count", slot.Count ?? 1, 1, EntitySlotValues.MaxCount) ?? 1,
                Allowed = SlotAllowed($"{slotPath}.allowed", slot.Allowed),
                WieldAs = wieldAs,
                Proficient = slot.Proficient ?? false,
                Reload = Reloads($"{slotPath}.reload", slot.Reload),
            });
        });
        return slots;
    }

    private EntitySlotAllowedRule SlotAllowed(string path, PackEntitySlotAllowedJson? allowed)
    {
        var kinds = ClosedList($"{path}.kinds", allowed?.Kinds, EntitySlotValues.Kinds);
        return new EntitySlotAllowedRule
        {
            Kinds = kinds.Count == 0 ? [EntitySlotValues.Weapon] : kinds,
            Categories = ClosedList($"{path}.categories", allowed?.Categories, EntitySlotValues.Categories),
            Range = ClosedValue($"{path}.range", allowed?.Range, EntitySlotValues.Ranges),
        };
    }

    private List<EntityReloadRule> Reloads(string path, List<PackEntityReloadJson?>? rows)
    {
        var result = new List<EntityReloadRule>();
        ForEach(path, rows, (reloadPath, reload) =>
        {
            var action = ClosedValue($"{reloadPath}.actionKind", reload.ActionKind, EntitySlotValues.ReloadActions);
            if (action is null && string.IsNullOrWhiteSpace(reload.ActionKind))
            {
                AddError($"{reloadPath}.actionKind", Strings.PackRequiredField);
            }

            result.Add(new EntityReloadRule
            {
                ActionKind = action ?? SeatCosts.Action,
                Count = RequiredInt($"{reloadPath}.count", reload.Count ?? 1, 1, EntitySlotValues.MaxReloadCount) ?? 1,
                WhenProperty = NullableText($"{reloadPath}.whenProperty", reload.WhenProperty, EntityReloadPropertyMaxLength),
            });
        });
        return result;
    }

    private List<EntitySlotLimitRule> EntitySlotLimits(string path, List<PackEntitySlotLimitJson?>? rows)
    {
        var result = new List<EntitySlotLimitRule>();
        ForEach(path, rows, (limitPath, limit) =>
        {
            var range = ClosedValue($"{limitPath}.range", limit.Range, EntitySlotValues.Ranges);
            if (range is null && string.IsNullOrWhiteSpace(limit.Range))
            {
                AddError($"{limitPath}.range", Strings.PackRequiredField);
            }

            var max = RequiredInt($"{limitPath}.max", limit.Max, 0, EntitySlotValues.MaxCount);
            if (range is not null && max is { } value)
            {
                result.Add(new EntitySlotLimitRule { Range = range, Max = value });
            }
        });
        return result;
    }

    private string EntityChangeWindow(string path, string? window) =>
        ClosedValue(path, window, EntitySlotValues.Windows) ?? EntitySlotValues.LongRest;

    private List<string> ClosedList(string path, List<string?>? values, IReadOnlyList<string> allowed)
    {
        var result = new List<string>();
        ForEachText(path, values, (itemPath, value) =>
        {
            if (!allowed.Contains(value, StringComparer.Ordinal))
            {
                AddError(itemPath, OneOf([.. allowed]));
            }
            else if (!result.Contains(value))
            {
                result.Add(value);
            }
        });
        return result;
    }

    private string? ClosedValue(string path, string? value, IReadOnlyList<string> allowed)
    {
        var text = value?.Trim();
        if (string.IsNullOrEmpty(text))
        {
            return null;
        }

        if (allowed.Contains(text, StringComparer.Ordinal))
        {
            return text;
        }

        AddError(path, OneOf([.. allowed]));
        return null;
    }
}

using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters.Entities;

public sealed class EntitySlotViews(EntityPlanner planner, EntityInstalledItems installedItems, IContentTextSource texts, ICatalogRepository catalog)
{
    public async Task<CharacterEntityDto> WithSlotsAsync(CharacterEntityDto dto, CharacterEntity entity, EntityRule? rule, CancellationToken cancellationToken)
    {
        ArgumentNullException.ThrowIfNull(dto);
        ArgumentNullException.ThrowIfNull(entity);
        if (rule is null || entity.IsForm)
        {
            return dto;
        }

        var owner = await planner.OwnerAsync(entity, cancellationToken);
        var installed = entity.Installed;
        var resolve = await installedItems.ResolverAsync(owner, installed.Select(i => i.ItemId), cancellationToken);
        var resolved = await texts.GetAsync(cancellationToken);
        var propertyName = await EntityPropertyNames.LoadAsync(catalog, resolved, cancellationToken);
        var slots = rule.Slots.Select(slot => new EntitySlotDto(
            slot.Key,
            slot.Name is null ? slot.Label : resolved.For(rule.TextSource, slot.Localized).Text("name", slot.Name),
            slot.Count,
            new EntitySlotAllowedDto(slot.Allowed.Kinds, slot.Allowed.Categories, slot.Allowed.Range),
            slot.WieldAs,
            slot.Proficient,
            EntityInstalledLines.ReloadLabels(slot, propertyName),
            [.. installed.Where(i => i.SlotKey == slot.Key).Select(i => new EntityInstalledItemDto(
                i.ItemId,
                resolve(i.ItemId)?.Item.Name ?? string.Empty,
                i.EnhancementIndex,
                rule.Upgrades.FirstOrDefault(u => u.Index == i.EnhancementIndex)?.Name))])).ToList();
        var upgrades = rule.Upgrades.Select(u => new EntityUpgradeDto(
            u.Index, u.Name, u.Level, u.Rule.InstalledEnhancement is not null,
            u.Rule.InstalledEnhancement is { Text: { } text } enhancement ? resolved.For(u.Rule.TextSource, enhancement.Localized).Text("text", text) : null)
        {
            Resource = u.Resource is { } resource && owner.Resources.FirstOrDefault(r => r.Key == resource.Key) is { } tracked
                ? new EntityUpgradeResourceDto(resource.Key, tracked.Name, tracked.Used, tracked.Max, tracked.Recharge.ToString())
                : null,
        }).ToList();
        return dto with
        {
            Slots = slots,
            SlotLimits = [.. rule.SlotLimits.Select(l => new EntitySlotLimitDto(l.Range, l.Max))],
            ChangeWindow = rule.Slots.Count == 0 ? null : rule.ChangeWindow,
            SlotWindowOpen = rule.Slots.Count > 0 && entity.WindowOpen(rule),
            Toggles = [.. rule.Toggles.Select(t => new EntityToggleDto(
                t.Key, resolved.For(rule.TextSource, t.Localized).Text("name", t.Name), rule.TogglesOn.Contains(t.Key, StringComparer.Ordinal), t.Size, t.BlocksEntering))],
            Upgrades = upgrades,
        };
    }
}

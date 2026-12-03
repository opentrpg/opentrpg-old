using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters.Entities;

public sealed class EntitySlots(
    EntityAccess access,
    EntityPlanner planner,
    EntityInstalledItems installedItems,
    ICharacterSheetService sheets,
    IDateTimeProvider clock,
    IContentTextSource texts)
{
    public async Task<CharacterEntityDto> InstallAsync(Guid currentUserId, Guid ownerId, Guid entityId, string slotKey, EntityInstallRequest request, CancellationToken cancellationToken = default)
    {
        var (context, rule) = await LoadAsync(currentUserId, ownerId, entityId, cancellationToken);
        var owner = context.Owner;
        var resolve = await installedItems.ResolverAsync(owner, owner.Items.Select(i => i.Id), cancellationToken);
        var weapon = resolve(request.ItemId) ?? throw AppException.NotFound(Strings.CharEntityItemNotOwned);
        var entry = owner.Character.FindItem(request.ItemId);
        if (entry.InstalledIn is { } installedIn)
        {
            throw AppException.Conflict(string.Format(Strings.ItemInstalledIn, installedIn));
        }

        var now = clock.UtcNow;
        context.Entity.Install(Shown(rule, await texts.GetAsync(cancellationToken)), slotKey, EntityInstalledItems.Candidate(weapon), id => resolve(id) is { } w && CombatCalculator.IsRanged(w.Item), context.IsDm, now);
        var unequipped = entry.Equipped;
        if (unequipped)
        {
            owner.Character.UpdateItem(entry.Id, new ItemUpdate { Equipped = false }, new ItemTraits(null, _ => null), now);
        }

        owner.Character.SetItemSystemState(entry.Id, entry.WithInstalledIn(context.Entity.Name), now);
        if (unequipped)
        {
            await sheets.RecalculateAsync(owner, cancellationToken);
        }

        return await access.SaveAsync(context, cancellationToken);
    }

    public async Task<CharacterEntityDto> UninstallAsync(Guid currentUserId, Guid ownerId, Guid entityId, string slotKey, Guid itemId, CancellationToken cancellationToken = default)
    {
        var (context, rule) = await LoadAsync(currentUserId, ownerId, entityId, cancellationToken);
        var now = clock.UtcNow;
        context.Entity.Uninstall(rule, slotKey, itemId, context.IsDm, now);
        Release(context.Owner, [itemId], now);
        return await access.SaveAsync(context, cancellationToken);
    }

    public async Task<CharacterEntityDto> CloseAsync(Guid currentUserId, Guid ownerId, Guid entityId, CancellationToken cancellationToken = default)
    {
        var (context, _) = await LoadAsync(currentUserId, ownerId, entityId, cancellationToken);
        context.Entity.CloseSlotWindow(clock.UtcNow);
        return await access.SaveAsync(context, cancellationToken);
    }

    public async Task<CharacterEntityDto> ToggleAsync(Guid currentUserId, Guid ownerId, Guid entityId, string key, EntityToggleRequest request, CancellationToken cancellationToken = default)
    {
        var (context, rule) = await LoadAsync(currentUserId, ownerId, entityId, cancellationToken);
        context.Entity.SetToggle(Shown(rule, await texts.GetAsync(cancellationToken)), key, request.On, context.Occupants.Count, clock.UtcNow);
        return await access.SaveAsync(context, cancellationToken);
    }

    public async Task<CharacterEntityDto> EnhanceAsync(
        Guid currentUserId, Guid ownerId, Guid entityId, string slotKey, Guid itemId, EntityEnhancementRequest request, CancellationToken cancellationToken = default)
    {
        var (context, rule) = await LoadAsync(currentUserId, ownerId, entityId, cancellationToken);
        context.Entity.Enhance(rule, slotKey, itemId, request.UpgradeIndex, context.IsDm, clock.UtcNow);
        return await access.SaveAsync(context, cancellationToken);
    }

    public static void Release(Dnd5eCharacter owner, IEnumerable<Guid> itemIds, DateTimeOffset now)
    {
        ArgumentNullException.ThrowIfNull(owner);
        foreach (var id in itemIds)
        {
            if (owner.Items.FirstOrDefault(i => i.Id == id) is { InstalledIn: not null } entry)
            {
                owner.Character.SetItemSystemState(entry.Id, entry.WithInstalledIn(null), now);
            }
        }
    }

    private async Task<(EntityContext Context, EntityRule Rule)> LoadAsync(Guid currentUserId, Guid ownerId, Guid entityId, CancellationToken cancellationToken)
    {
        var context = await access.LoadAsync(currentUserId, ownerId, entityId, EntityActor.OwnerOrDm, cancellationToken);
        var rule = await planner.RuleAsync(context.Entity, cancellationToken, context.Owner) ?? throw EntityPlanner.NoEntity();
        return (context, rule);
    }

    private static EntityRule Shown(EntityRule rule, ContentTexts texts) => rule with
    {
        Slots = [.. rule.Slots.Select(s => s.Name is null ? s : s with { Name = texts.For(rule.TextSource, s.Localized).Text("name", s.Name) })],
        Toggles = [.. rule.Toggles.Select(t => t with { Name = texts.For(rule.TextSource, t.Localized).Text("name", t.Name) })],
    };
}

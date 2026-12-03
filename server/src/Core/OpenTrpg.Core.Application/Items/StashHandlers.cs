using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Domain.Campaigns;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Application.Systems;

namespace OpenTrpg.Core.Application.Items;

public sealed class GetStashHandler(ICampaignAccess access, StashSupport support)
{
    public async Task<PartyStashDto> HandleAsync(Guid currentUserId, Guid campaignId, CancellationToken cancellationToken = default)
    {
        await access.RequireAsync(campaignId, currentUserId, CampaignRole.Player, cancellationToken);
        return await support.BuildAsync(campaignId, cancellationToken);
    }
}

public sealed class AddStashItemHandler(
    ICampaignAccess access,
    StashSupport support,
    InventoryOperations operations,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    IDateTimeProvider clock)
{
    public async Task<PartyStashItemDto> HandleAsync(Guid currentUserId, Guid campaignId, AddStashItemRequest request, CancellationToken cancellationToken = default)
    {
        await access.RequireAsync(campaignId, currentUserId, CampaignRole.DM, cancellationToken);
        var (template, overrides) = await operations.ResolveAddAsync(
            campaignId,
            new AddInventoryItemRequest { TemplateId = request.TemplateId, Overrides = request.Overrides, Quantity = request.Quantity },
            cancellationToken);
        var effective = EffectiveItem.Resolve(template, overrides);
        var now = clock.UtcNow;

        var item = await support.PutAsync(campaignId, template?.Id, overrides, effective, request.Quantity, request.Notes, null, null, currentUserId, now, cancellationToken);
        support.Record(campaignId, null, currentUserId, TransactionType.StashAdd, effective.Name, request.Quantity, 0, now);

        await unitOfWork.SaveChangesAsync(cancellationToken);
        await notifier.StashUpdatedAsync(campaignId, now, cancellationToken);
        return await support.BuildItemAsync(item, cancellationToken);
    }
}

public sealed class UpdateStashItemHandler(
    ICampaignAccess access,
    StashSupport support,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    IDateTimeProvider clock)
{
    public async Task<PartyStashItemDto> HandleAsync(Guid currentUserId, Guid campaignId, Guid itemId, UpdateStashItemRequest request, CancellationToken cancellationToken = default)
    {
        await access.RequireAsync(campaignId, currentUserId, CampaignRole.DM, cancellationToken);
        var item = await support.LoadItemAsync(campaignId, itemId, cancellationToken);
        item.Update(request.Quantity, request.Notes.IsSet, request.Notes.Value);

        await unitOfWork.SaveChangesAsync(cancellationToken);
        await notifier.StashUpdatedAsync(campaignId, clock.UtcNow, cancellationToken);
        return await support.BuildItemAsync(item, cancellationToken);
    }
}

public sealed class DeleteStashItemHandler(
    ICampaignAccess access,
    StashSupport support,
    IPartyStashRepository stash,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    IDateTimeProvider clock)
{
    public async Task HandleAsync(Guid currentUserId, Guid campaignId, Guid itemId, CancellationToken cancellationToken = default)
    {
        await access.RequireAsync(campaignId, currentUserId, CampaignRole.DM, cancellationToken);
        var item = await support.LoadItemAsync(campaignId, itemId, cancellationToken);
        var effective = EffectiveItem.Resolve(await support.TemplateAsync(item.TemplateId, cancellationToken), item.Overrides);
        var now = clock.UtcNow;

        stash.Remove(item);
        support.Record(campaignId, null, currentUserId, TransactionType.StashRemove, effective.Name, item.Quantity, 0, now);

        await unitOfWork.SaveChangesAsync(cancellationToken);
        await notifier.StashUpdatedAsync(campaignId, now, cancellationToken);
    }
}

public sealed class TakeStashItemHandler(
    ICampaignAccess access,
    StashSupport support,
    IPartyStashRepository stash,
    InventoryHooks hooks,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    IDateTimeProvider clock)
{
    public async Task<PartyStashDto> HandleAsync(Guid currentUserId, Guid campaignId, Guid itemId, TakeStashItemRequest request, CancellationToken cancellationToken = default)
    {
        var role = await access.RequireAsync(campaignId, currentUserId, CampaignRole.Player, cancellationToken);
        var isDm = role.IsAtLeast(CampaignRole.DM);
        if (!isDm && !(await support.CampaignAsync(campaignId, cancellationToken)).PlayersCanTakeFromStash)
        {
            throw StashErrors.PlayersCannotTake();
        }

        var item = await support.LoadItemAsync(campaignId, itemId, cancellationToken);
        var character = await support.LoadCharacterAsync(campaignId, request.CharacterId, currentUserId, isDm, cancellationToken);
        if (request.Quantity > item.Quantity)
        {
            throw AppException.Validation("quantity", string.Format(Strings.ItemStashOnlyUnits, item.Quantity));
        }

        var effective = EffectiveItem.Resolve(await support.TemplateAsync(item.TemplateId, cancellationToken), item.Overrides);
        var now = clock.UtcNow;
        var received = character.ReceiveItem(item.TemplateId, item.Overrides.Copy(), request.Quantity, await support.StackableAsync(campaignId, effective, cancellationToken), item.Charges, item.ChargesMax, now);
        await hooks.ChangedAsync(character, InventoryChangeKinds.Added, received.Id, cancellationToken);
        item.RemoveQuantity(request.Quantity);
        if (item.Quantity == 0)
        {
            stash.Remove(item);
        }

        support.Record(campaignId, character.Id, currentUserId, TransactionType.StashTake, effective.Name, request.Quantity, 0, now);

        await unitOfWork.SaveChangesAsync(cancellationToken);
        await notifier.StashUpdatedAsync(campaignId, now, cancellationToken);
        await notifier.CharacterUpdatedAsync(campaignId, character.Id, now, cancellationToken);
        return await support.BuildAsync(campaignId, cancellationToken);
    }
}

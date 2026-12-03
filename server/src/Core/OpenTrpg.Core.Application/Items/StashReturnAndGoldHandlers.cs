using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Campaigns;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Party;
using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Domain.Campaigns;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Application.Systems;

namespace OpenTrpg.Core.Application.Items;

public sealed class ReturnStashItemHandler(
    ICampaignAccess access,
    StashSupport support,
    InventoryReader inventory,
    InventoryHooks hooks,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    IDateTimeProvider clock)
{
    public async Task<PartyStashDto> HandleAsync(Guid currentUserId, Guid campaignId, ReturnStashItemRequest request, CancellationToken cancellationToken = default)
    {
        var role = await access.RequireAsync(campaignId, currentUserId, CampaignRole.Player, cancellationToken);
        var isDm = role.IsAtLeast(CampaignRole.DM);
        if (!isDm && !(await support.CampaignAsync(campaignId, cancellationToken)).PlayersCanTakeFromStash)
        {
            throw StashErrors.PlayersCannotTake();
        }

        var character = await support.LoadCharacterAsync(campaignId, request.CharacterId, currentUserId, isDm, cancellationToken);
        var entry = character.FindItem(request.CharacterItemId);
        if (entry.Attuned)
        {
            throw AppException.Validation("characterItemId", Strings.ItemStashEndAttunement);
        }

        if (request.Quantity > entry.Quantity)
        {
            throw AppException.Validation("quantity", string.Format(Strings.ItemOnlyUnits, entry.Quantity));
        }

        var templates = await inventory.TemplatesAsync(character, cancellationToken);
        var effective = InventoryView.Resolve(templates, entry);
        var overrides = entry.Overrides.Copy();
        var (templateId, charges, chargesMax, wasEquipped) = (entry.TemplateId, entry.Charges, entry.ChargesMax, entry.Equipped);
        var now = clock.UtcNow;

        character.RemoveItem(entry.Id, request.Quantity, now);
        if (wasEquipped)
        {
            await hooks.ChangedAsync(character, InventoryChangeKinds.Returned, entry.Id, cancellationToken);
        }

        await support.PutAsync(campaignId, templateId, overrides, effective, request.Quantity, null, charges, chargesMax, currentUserId, now, cancellationToken);
        support.Record(campaignId, character.Id, currentUserId, TransactionType.StashReturn, effective.Name, request.Quantity, 0, now);

        await unitOfWork.SaveChangesAsync(cancellationToken);
        await notifier.StashUpdatedAsync(campaignId, now, cancellationToken);
        await notifier.CharacterUpdatedAsync(campaignId, character.Id, now, cancellationToken);
        return await support.BuildAsync(campaignId, cancellationToken);
    }
}

public sealed class StashGoldHandler(
    ICampaignAccess access,
    ICampaignRepository campaigns,
    StashSupport support,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    IDateTimeProvider clock)
{
    public async Task<PartyStashDto> HandleAsync(Guid currentUserId, Guid campaignId, StashGoldRequest request, CancellationToken cancellationToken = default)
    {
        await access.RequireAsync(campaignId, currentUserId, CampaignRole.DM, cancellationToken);
        var campaign = await campaigns.GetWithMembersAsync(campaignId, cancellationToken) ?? throw CampaignErrors.CampaignNotFound();
        var now = clock.UtcNow;

        campaign.AdjustStashGold(request.DeltaCp, now);
        support.Record(
            campaignId,
            null,
            currentUserId,
            TransactionType.StashGoldAdd,
            request.DeltaCp > 0 ? StashSupport.GoldAddedName : StashSupport.GoldWithdrawnName,
            1,
            Math.Abs((long)request.DeltaCp),
            now);

        await unitOfWork.SaveChangesAsync(cancellationToken);
        await notifier.StashUpdatedAsync(campaignId, now, cancellationToken);
        return await support.BuildAsync(campaignId, cancellationToken);
    }
}

public sealed class SplitStashGoldHandler(
    PartyLoader party,
    ICampaignRepository campaigns,
    StashSupport support,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    IDateTimeProvider clock)
{
    public async Task<PartyStashDto> HandleAsync(Guid currentUserId, Guid campaignId, SplitStashGoldRequest request, CancellationToken cancellationToken = default)
    {
        var targets = PartyLoader.Select(await party.LoadAsync(campaignId, currentUserId, cancellationToken), request.CharacterIds);
        var campaign = await campaigns.GetWithMembersAsync(campaignId, cancellationToken) ?? throw CampaignErrors.CampaignNotFound();
        var now = clock.UtcNow;

        var share = campaign.SplitStashGold(targets.Count, now);
        foreach (var character in targets)
        {
            character.AdjustMoney(share, now);
            support.Record(campaignId, character.Id, currentUserId, TransactionType.StashGoldSplit, StashSupport.GoldShareName, 1, share, now);
        }

        await unitOfWork.SaveChangesAsync(cancellationToken);
        await notifier.StashUpdatedAsync(campaignId, now, cancellationToken);
        foreach (var character in targets)
        {
            await notifier.CharacterUpdatedAsync(campaignId, character.Id, now, cancellationToken);
        }

        return await support.BuildAsync(campaignId, cancellationToken);
    }
}

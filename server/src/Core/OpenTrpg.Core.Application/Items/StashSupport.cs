using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Campaigns;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Domain.Campaigns;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Application.Systems;

namespace OpenTrpg.Core.Application.Items;

public static class StashErrors
{
    public static AppException ItemNotFound() => AppException.NotFound(Strings.ItemStashNotFound);

    public static AppException PlayersCannotTake() => AppException.Forbidden(Strings.ItemStashPlayersCannotTake);
}

public sealed class StashSupport(
    ICampaignRepository campaigns,
    IPartyStashRepository stash,
    ICharacterRepository characters,
    IItemTemplateRepository templates,
    IUserRepository users,
    ITransactionRepository transactions,
    CampaignSystems systems)
{
    public async Task<PartyStashItem> LoadItemAsync(Guid campaignId, Guid itemId, CancellationToken cancellationToken)
    {
        var item = await stash.GetAsync(itemId, cancellationToken);
        return item is not null && item.CampaignId == campaignId ? item : throw StashErrors.ItemNotFound();
    }

    public async Task<Character> LoadCharacterAsync(Guid campaignId, Guid characterId, Guid actorUserId, bool actorIsDm, CancellationToken cancellationToken)
    {
        var character = await characters.GetWithDetailsAsync(characterId, cancellationToken);
        if (character is null || character.CampaignId != campaignId)
        {
            throw AppException.Validation("characterId", Strings.ItemStashCharacterNotInCampaign);
        }

        return actorIsDm || character.IsOwnedBy(actorUserId)
            ? character
            : throw AppException.Forbidden(Strings.ItemStashOwnCharactersOnly);
    }

    public async Task<Campaign> CampaignAsync(Guid campaignId, CancellationToken cancellationToken) =>
        await campaigns.GetByIdAsync(campaignId, cancellationToken) ?? throw CampaignErrors.CampaignNotFound();

    public async Task<ItemTemplate?> TemplateAsync(Guid? templateId, CancellationToken cancellationToken) =>
        templateId is { } id ? (await templates.ListByIdsAsync([id], cancellationToken)).SingleOrDefault() : null;

    public async Task<bool> StackableAsync(Guid campaignId, EffectiveItem effective, CancellationToken cancellationToken) =>
        (await systems.ForCampaignAsync(campaignId, cancellationToken)).Items.IsStackable(effective);

    public async Task<PartyStashItem> PutAsync(
        Guid campaignId,
        Guid? templateId,
        ItemOverrides overrides,
        EffectiveItem effective,
        int quantity,
        string? notes,
        int? charges,
        int? chargesMax,
        Guid actorUserId,
        DateTimeOffset now,
        CancellationToken cancellationToken)
    {
        var hasCharges = chargesMax is not null;
        if (await StackableAsync(campaignId, effective, cancellationToken) && string.IsNullOrWhiteSpace(notes))
        {
            var existing = (await stash.ListByCampaignAsync(campaignId, cancellationToken))
                .FirstOrDefault(i => i.CanStackWith(templateId, overrides, hasCharges));
            if (existing is not null)
            {
                existing.AddQuantity(quantity);
                return existing;
            }
        }

        var item = PartyStashItem.Create(campaignId, templateId, overrides, quantity, notes, actorUserId, now, charges, chargesMax);
        stash.Add(item);
        return item;
    }

    public void Record(Guid campaignId, Guid? characterId, Guid actorUserId, TransactionType type, string itemName, int quantity, long total, DateTimeOffset now) =>
        transactions.Add(Transaction.Record(campaignId, null, characterId, actorUserId, type, itemName, quantity, total, now));

    public async Task<PartyStashDto> BuildAsync(Guid campaignId, CancellationToken cancellationToken)
    {
        var campaign = await CampaignAsync(campaignId, cancellationToken);
        var items = await stash.ListByCampaignAsync(campaignId, cancellationToken);
        var loaded = await InventoryView.LoadTemplatesAsync(templates, items.Select(i => i.TemplateId), cancellationToken);
        var names = await users.GetDisplayNamesAsync(items.Select(i => i.AddedByUserId).Distinct().ToList(), cancellationToken);
        var itemSystem = (await systems.ForCampaignAsync(campaignId, cancellationToken)).Items;
        return new PartyStashDto(
            campaign.StashMoney,
            campaign.PlayersCanTakeFromStash,
            items.Select(i => ToDto(i, InventoryView.TemplateOf(loaded, i.TemplateId), names.GetValueOrDefault(i.AddedByUserId), itemSystem)).ToList());
    }

    public async Task<PartyStashItemDto> BuildItemAsync(PartyStashItem item, CancellationToken cancellationToken)
    {
        var template = await TemplateAsync(item.TemplateId, cancellationToken);
        var names = await users.GetDisplayNamesAsync([item.AddedByUserId], cancellationToken);
        var itemSystem = (await systems.ForCampaignAsync(item.CampaignId, cancellationToken)).Items;
        return ToDto(item, template, names.GetValueOrDefault(item.AddedByUserId), itemSystem);
    }

    private static PartyStashItemDto ToDto(PartyStashItem item, ItemTemplate? template, string? addedBy, IItemSystem itemSystem) => new(
        item.Id,
        item.TemplateId,
        EffectiveItemDto.From(EffectiveItem.Resolve(template, item.Overrides), itemSystem),
        item.Quantity,
        item.Charges,
        item.ChargesMax,
        item.Notes,
        item.AddedAt,
        addedBy);
}

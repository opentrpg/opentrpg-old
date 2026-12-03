using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Domain.Campaigns;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;
using FluentValidation;
using OpenTrpg.Core.Application.Systems;

namespace OpenTrpg.Core.Application.Items;

public sealed record BuyRequest(Guid CharacterId, Guid ShopItemId, int Quantity = 1);

public sealed class BuyRequestValidator : AbstractValidator<BuyRequest>
{
    public BuyRequestValidator()
    {
        RuleFor(x => x.CharacterId).NotEmpty().WithMessage(_ => Strings.ItemCharacterRequired);
        RuleFor(x => x.ShopItemId).NotEmpty().WithMessage(_ => Strings.ItemShopItemRequired);
        RuleFor(x => x.Quantity).InclusiveBetween(1, ItemLimits.MaxQuantity)
            .WithMessage(_ => string.Format(Strings.ItemQuantityOutOfRange, ItemLimits.MaxQuantity));
    }
}

public sealed record SellRequest(Guid CharacterId, Guid ItemId, int Quantity = 1);

public sealed class SellRequestValidator : AbstractValidator<SellRequest>
{
    public SellRequestValidator()
    {
        RuleFor(x => x.CharacterId).NotEmpty().WithMessage(_ => Strings.ItemCharacterRequired);
        RuleFor(x => x.ItemId).NotEmpty().WithMessage(_ => Strings.ItemSellItemRequired);
        RuleFor(x => x.Quantity).InclusiveBetween(1, ItemLimits.MaxQuantity)
            .WithMessage(_ => string.Format(Strings.ItemQuantityOutOfRange, ItemLimits.MaxQuantity));
    }
}

public sealed class TradeLoader(ShopLoader shops, ICharacterRepository characters)
{
    public async Task<(Shop Shop, Character Character)> LoadAsync(Guid shopId, Guid characterId, Guid actorUserId, CancellationToken cancellationToken)
    {
        var loaded = await shops.LoadAsync(shopId, actorUserId, hideClosedFromPlayers: false, cancellationToken);
        var character = await characters.GetWithDetailsAsync(characterId, cancellationToken);
        if (character is null || character.CampaignId != loaded.Shop.CampaignId)
        {
            throw AppException.Validation("characterId", Strings.ItemTradeCharacterNotInCampaign);
        }

        if (!character.CanViewSheet(actorUserId, loaded.IsDm))
        {
            throw AppException.Forbidden(Strings.ItemTradeOwnCharactersOnly);
        }

        return (loaded.Shop, character);
    }
}

public sealed class BuyHandler(
    TradeLoader loader,
    IItemTemplateRepository templates,
    ITransactionRepository transactions,
    InventoryReader inventory,
    InventoryHooks hooks,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    IDateTimeProvider clock)
{
    public async Task<TradeResultDto> HandleAsync(Guid currentUserId, Guid shopId, BuyRequest request, CancellationToken cancellationToken = default)
    {
        var (shop, character) = await loader.LoadAsync(shopId, request.CharacterId, currentUserId, cancellationToken);
        shop.EnsureOpen();
        var shopItem = shop.FindItem(request.ShopItemId);
        var template = shopItem.TemplateId is { } templateId ? (await templates.ListByIdsAsync([templateId], cancellationToken)).SingleOrDefault() : null;
        var effective = EffectiveItem.Resolve(template, shopItem.Overrides);
        var now = clock.UtcNow;

        var total = shop.SellToCharacter(shopItem.Id, request.Quantity, now);
        if (total > character.Money)
        {
            throw AppException.Validation("quantity", Strings.ItemTradeNotEnoughMoney);
        }

        character.AdjustMoney(-total, now);
        var added = character.AddItem(shopItem.TemplateId, shopItem.Overrides.Copy(), request.Quantity, (await inventory.ItemsAsync(character.CampaignId, cancellationToken)).IsStackable(effective), now);
        await hooks.ChangedAsync(character, InventoryChangeKinds.Added, added.Id, cancellationToken);
        var transaction = Transaction.Record(shop.CampaignId, shop.Id, character.Id, currentUserId, TransactionType.Purchase, effective.Name, request.Quantity, total, now);
        transactions.Add(transaction);

        await unitOfWork.SaveChangesAsync(cancellationToken);
        await TradeEvents.PublishAsync(notifier, shop, character, now, cancellationToken);
        return new TradeResultDto(
            await inventory.BuildAsync(character, cancellationToken),
            await TradeEvents.ToDtoAsync(transactions, transaction, cancellationToken));
    }
}

public sealed class SellHandler(
    TradeLoader loader,
    ITransactionRepository transactions,
    InventoryReader inventory,
    InventoryHooks hooks,
    CampaignSystems systems,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    IDateTimeProvider clock)
{
    public async Task<TradeResultDto> HandleAsync(Guid currentUserId, Guid shopId, SellRequest request, CancellationToken cancellationToken = default)
    {
        var (shop, character) = await loader.LoadAsync(shopId, request.CharacterId, currentUserId, cancellationToken);
        shop.EnsureOpen();
        var item = character.FindItem(request.ItemId);
        await hooks.EnsureUnlockedAsync(character, item, ItemEntryUses.Sell, "itemId", cancellationToken);

        if (request.Quantity > item.Quantity)
        {
            throw AppException.Validation("quantity", string.Format(Strings.ItemOnlyUnits, item.Quantity));
        }

        var loadedTemplates = await inventory.TemplatesAsync(character, cancellationToken);
        var template = InventoryView.TemplateOf(loadedTemplates, item.TemplateId);
        var effective = EffectiveItem.Resolve(template, item.Overrides);
        var matching = shop.FindMatching(item.TemplateId);
        var referencePrice = matching?.Price ?? template?.Cost
            ?? throw AppException.Validation("itemId", Strings.ItemSellNoReferencePrice);
        var now = clock.UtcNow;

        var total = shop.BuyFromCharacter(matching, referencePrice, request.Quantity, now);
        var wasEquipped = item.Equipped;
        MoneyLimits.EnsureCharacterCanReceive(character, total, (await systems.ForCharacterAsync(character, cancellationToken)).Currency);
        character.RemoveItem(item.Id, request.Quantity, now);
        character.AdjustMoney(total, now);
        if (wasEquipped)
        {
            await hooks.ChangedAsync(character, InventoryChangeKinds.Sold, item.Id, cancellationToken);
        }

        var transaction = Transaction.Record(shop.CampaignId, shop.Id, character.Id, currentUserId, TransactionType.Sale, effective.Name, request.Quantity, total, now);
        transactions.Add(transaction);

        await unitOfWork.SaveChangesAsync(cancellationToken);
        await TradeEvents.PublishAsync(notifier, shop, character, now, cancellationToken);
        return new TradeResultDto(
            await inventory.BuildAsync(character, cancellationToken),
            await TradeEvents.ToDtoAsync(transactions, transaction, cancellationToken));
    }
}

internal static class TradeEvents
{
    public static async Task PublishAsync(ICampaignNotifier notifier, Shop shop, Character character, DateTimeOffset now, CancellationToken cancellationToken)
    {
        await notifier.CharacterUpdatedAsync(character.CampaignId, character.Id, now, cancellationToken);
        await notifier.NotifyAsync(new CampaignEvent(CampaignEventTypes.ShopUpdated, shop.CampaignId, null, shop.Id, now), cancellationToken);
    }

    public static async Task<TransactionDto> ToDtoAsync(ITransactionRepository transactions, Transaction transaction, CancellationToken cancellationToken) =>
        TransactionDto.From(await transactions.GetViewAsync(transaction.Id, cancellationToken) ?? throw new InvalidOperationException("Saved transaction not found."));
}

public sealed record ListTransactionsQuery(Guid? CharacterId, int? Page, int? PageSize);

public sealed class ListTransactionsQueryValidator : AbstractValidator<ListTransactionsQuery>
{
    public const int DefaultPageSize = 50;
    public const int MaxPageSize = 200;

    public ListTransactionsQueryValidator()
    {
        RuleFor(x => x.Page).GreaterThanOrEqualTo(1).WithMessage(_ => Strings.ItemPageInvalid);
        RuleFor(x => x.PageSize).InclusiveBetween(1, MaxPageSize).WithMessage(_ => string.Format(Strings.ItemPageSizeOutOfRange, MaxPageSize));
    }
}

public sealed class ListTransactionsHandler(ICampaignAccess access, ITransactionRepository transactions)
{
    public async Task<PagedResult<TransactionDto>> HandleAsync(Guid currentUserId, Guid campaignId, ListTransactionsQuery query, CancellationToken cancellationToken = default)
    {
        var role = await access.RequireAsync(campaignId, currentUserId, CampaignRole.Player, cancellationToken);
        var page = query.Page ?? 1;
        var pageSize = query.PageSize ?? ListTransactionsQueryValidator.DefaultPageSize;
        var (items, total) = await transactions.ListViewsAsync(
            new TransactionQuery(
                campaignId,
                query.CharacterId,
                role.IsAtLeast(CampaignRole.DM) ? null : currentUserId),
            (page - 1) * pageSize,
            pageSize,
            cancellationToken);
        return new PagedResult<TransactionDto>(
            items.Select(TransactionDto.From).ToList(),
            total,
            page,
            pageSize);
    }
}

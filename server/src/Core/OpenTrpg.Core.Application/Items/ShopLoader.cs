using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Domain.Campaigns;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Application.Systems;

namespace OpenTrpg.Core.Application.Items;

public sealed record LoadedShop(Shop Shop, CampaignRole Role)
{
    public bool IsDm => Role.IsAtLeast(CampaignRole.DM);
}

public sealed class ShopLoader(IShopRepository shops, ICampaignAccess access, IItemTemplateRepository templates, CampaignSystems systems)
{
    public async Task<LoadedShop> LoadAsync(Guid shopId, Guid actorUserId, bool hideClosedFromPlayers, CancellationToken cancellationToken)
    {
        var shop = await shops.GetWithItemsAsync(shopId, cancellationToken) ?? throw ItemErrors.ShopNotFound();
        var role = await access.GetRoleAsync(shop.CampaignId, actorUserId, cancellationToken) ?? throw ItemErrors.ShopNotFound();
        var loaded = new LoadedShop(shop, role);
        if (hideClosedFromPlayers && !loaded.IsDm && !shop.IsOpen)
        {
            throw ItemErrors.ShopNotFound();
        }

        return loaded;
    }

    public async Task<Shop> LoadForDmAsync(Guid shopId, Guid actorUserId, CancellationToken cancellationToken)
    {
        var loaded = await LoadAsync(shopId, actorUserId, hideClosedFromPlayers: false, cancellationToken);
        return loaded.IsDm ? loaded.Shop : throw AppException.Forbidden(Strings.ItemShopDmOnly);
    }

    public async Task<ShopDto> ToDtoAsync(Shop shop, CancellationToken cancellationToken)
    {
        var loaded = await InventoryView.LoadTemplatesAsync(templates, shop.Items.Select(i => i.TemplateId), cancellationToken);
        var items = await ItemsAsync(shop.CampaignId, cancellationToken);
        return new ShopDto(
            shop.Id,
            shop.CampaignId,
            shop.Name,
            shop.Description,
            shop.IsOpen,
            shop.BuybackPercent,
            shop.Items
                .OrderBy(i => i.SortOrder)
                .ThenBy(i => i.Id)
                .Select(i => ShopItemDto.From(i, InventoryView.TemplateOf(loaded, i.TemplateId), items))
                .ToList());
    }

    public async Task<ShopItemDto> ToDtoAsync(Shop shop, ShopItem item, CancellationToken cancellationToken)
    {
        var template = item.TemplateId is { } id ? (await templates.ListByIdsAsync([id], cancellationToken)).SingleOrDefault() : null;
        return ShopItemDto.From(item, template, await ItemsAsync(shop.CampaignId, cancellationToken));
    }

    public async Task<IItemSystem> ItemsAsync(Guid campaignId, CancellationToken cancellationToken) =>
        (await systems.ForCampaignAsync(campaignId, cancellationToken)).Items;

    public async Task<ItemTemplate?> VisibleTemplateAsync(Guid campaignId, Guid? templateId, CancellationToken cancellationToken) =>
        templateId is { } id
            ? await templates.GetSelectableAsync(campaignId, id, cancellationToken) ?? throw ItemErrors.UnknownTemplate()
            : null;
}

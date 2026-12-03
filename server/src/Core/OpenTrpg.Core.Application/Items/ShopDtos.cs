using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;

namespace OpenTrpg.Core.Application.Items;

public sealed record ShopItemDto(
    Guid Id,
    Guid? TemplateId,
    int PriceCp,
    int? Stock,
    int SortOrder,
    ItemOverridesDto Overrides,
    EffectiveItemDto Effective)
{
    public static ShopItemDto From(ShopItem item, ItemTemplate? template) => new(
        item.Id,
        item.TemplateId,
        item.Price,
        item.Stock,
        item.SortOrder,
        ItemOverridesDto.From(item.Overrides),
        EffectiveItemDto.From(EffectiveItem.Resolve(template, item.Overrides)));
}

public sealed record ShopDto(
    Guid Id,
    Guid CampaignId,
    string Name,
    string? Description,
    bool IsOpen,
    int BuybackPercent,
    IReadOnlyList<ShopItemDto> Items);

public sealed record ShopSummaryDto(Guid Id, Guid CampaignId, string Name, string? Description, bool IsOpen, int BuybackPercent, int ItemCount);

public sealed record TransactionDto(
    Guid Id,
    Guid? ShopId,
    string? ShopName,
    Guid? CharacterId,
    string? CharacterName,
    Guid? ActorUserId,
    string? ActorDisplayName,
    string Type,
    string ItemName,
    int Quantity,
    int TotalCp,
    DateTimeOffset At)
{
    public static TransactionDto From(TransactionView view)
    {
        var t = view.Transaction;
        return new TransactionDto(
            t.Id, t.ShopId, view.ShopName, t.CharacterId, view.CharacterName, t.ActorUserId, view.ActorDisplayName,
            t.Type.ToString(), t.ItemName, t.Quantity, t.Total, t.At);
    }
}

public sealed record TradeResultDto(InventoryDto Inventory, TransactionDto Transaction);

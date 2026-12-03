using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Resources;

namespace OpenTrpg.Core.Domain.Items;

public sealed class ShopItem
{
    private ShopItem()
    {
    }

    public Guid Id { get; init; } = Guid.NewGuid();

    public Guid ShopId { get; private set; }

    public Guid? TemplateId { get; private set; }

    public ItemOverrides Overrides { get; private set; } = ItemOverrides.None();

    public int Price { get; private set; }

    public int? Stock { get; private set; }

    public int SortOrder { get; private set; }

    public int Version { get; private set; }

    internal static ShopItem Create(Guid shopId, Guid? templateId, ItemOverrides overrides, int priceCp, int? stock, int sortOrder)
    {
        ValidatePrice(priceCp);
        ValidateStock(stock);
        return new ShopItem
        {
            ShopId = shopId,
            TemplateId = templateId,
            Overrides = overrides,
            Price = priceCp,
            Stock = stock,
            SortOrder = sortOrder,
        };
    }

    public void Update(int? priceCp, bool setStock, int? stock, ItemOverrides? overrides, int? sortOrder)
    {
        if (priceCp is { } price)
        {
            ValidatePrice(price);
        }

        if (setStock)
        {
            ValidateStock(stock);
        }

        var normalized = overrides?.Normalize();
        if (normalized is not null && TemplateId is null && normalized.Name is null)
        {
            throw DomainException.RuleViolation(Strings.ItemWithoutTemplateNeedsName);
        }

        Price = priceCp ?? Price;
        if (setStock)
        {
            Stock = stock;
        }

        Overrides = normalized ?? Overrides;
        SortOrder = sortOrder ?? SortOrder;
        Version++;
    }

    internal void TakeStock(int quantity)
    {
        if (quantity is < 1 or > ItemLimits.MaxQuantity)
        {
            throw DomainException.RuleViolation(string.Format(Strings.QuantityRange, ItemLimits.MaxQuantity));
        }

        if (Stock is { } stock)
        {
            if (stock < quantity)
            {
                throw DomainException.RuleViolation(stock == 0 ? Strings.ShopItemOutOfStock : string.Format(Strings.ShopItemOnlyUnitsLeft, stock));
            }

            Stock = stock - quantity;
            Version++;
        }
    }

    internal void ReturnStock(int quantity)
    {
        if (Stock is { } stock)
        {
            Stock = (int)Math.Min((long)stock + quantity, ItemLimits.MaxStock);
            Version++;
        }
    }

    private static void ValidatePrice(int priceCp)
    {
        if (priceCp is < 0 or > ItemLimits.MaxCostCp)
        {
            throw DomainException.RuleViolation(string.Format(Strings.ShopItemPriceRange, ItemLimits.MaxCostCp));
        }
    }

    private static void ValidateStock(int? stock)
    {
        if (stock is < 0 or > ItemLimits.MaxStock)
        {
            throw DomainException.RuleViolation(string.Format(Strings.ShopItemStockRange, ItemLimits.MaxStock));
        }
    }
}

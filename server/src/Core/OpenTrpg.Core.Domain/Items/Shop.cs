using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Resources;

namespace OpenTrpg.Core.Domain.Items;

public sealed class Shop : EntityBase
{
    public const int NameMaxLength = 100;
    public const int DescriptionMaxLength = 5000;
    public const int DefaultBuybackPercent = 50;

    private readonly List<ShopItem> _items = [];

    private Shop()
    {
    }

    public Guid CampaignId { get; private set; }

    public string Name { get; private set; } = string.Empty;

    public string? Description { get; private set; }

    public bool IsOpen { get; private set; }

    public int BuybackPercent { get; private set; } = DefaultBuybackPercent;

    public DateTimeOffset UpdatedAt { get; private set; }

    public IReadOnlyCollection<ShopItem> Items => _items;

    public static Shop Create(Guid campaignId, string name, string? description, int? buybackPercent, DateTimeOffset now)
    {
        var shop = new Shop
        {
            CampaignId = campaignId,
            Name = NormalizeName(name),
            Description = NormalizeDescription(description),
            BuybackPercent = ValidateBuyback(buybackPercent ?? DefaultBuybackPercent),
            CreatedAt = now,
            UpdatedAt = now,
        };
        return shop;
    }

    public void Update(string? name, string? description, bool? isOpen, int? buybackPercent, DateTimeOffset now)
    {
        var newName = name is null ? Name : NormalizeName(name);
        var newDescription = description is null ? Description : NormalizeDescription(description);
        var newBuyback = buybackPercent is null ? BuybackPercent : ValidateBuyback(buybackPercent.Value);

        Name = newName;
        Description = newDescription;
        IsOpen = isOpen ?? IsOpen;
        BuybackPercent = newBuyback;
        UpdatedAt = now;
    }

    public void EnsureOpen()
    {
        if (!IsOpen)
        {
            throw DomainException.Conflict(Strings.ShopClosed);
        }
    }

    public ShopItem FindItem(Guid shopItemId) =>
        _items.FirstOrDefault(i => i.Id == shopItemId) ?? throw DomainException.NotFound(Strings.ShopItemNotInShop);

    public ShopItem AddItem(Guid? templateId, ItemOverrides overrides, int priceCp, int? stock, DateTimeOffset now)
    {
        var normalized = overrides.Normalize();
        if (templateId is null && normalized.Name is null)
        {
            throw DomainException.RuleViolation(Strings.ItemWithoutTemplateNeedsName);
        }

        var sortOrder = _items.Count == 0 ? 0 : _items.Max(i => i.SortOrder) + 1;
        var item = ShopItem.Create(Id, templateId, normalized, priceCp, stock, sortOrder);
        _items.Add(item);
        UpdatedAt = now;
        return item;
    }

    public void RemoveItem(Guid shopItemId, DateTimeOffset now)
    {
        _items.Remove(FindItem(shopItemId));
        UpdatedAt = now;
    }

    public long SellToCharacter(Guid shopItemId, int quantity, DateTimeOffset now)
    {
        EnsureOpen();
        var item = FindItem(shopItemId);
        item.TakeStock(quantity);
        UpdatedAt = now;
        return (long)item.Price * quantity;
    }

    public ShopItem? FindMatching(Guid? templateId) => templateId is null
        ? null
        : _items.Where(i => i.TemplateId == templateId).OrderBy(i => i.Overrides.IsEmpty ? 0 : 1).ThenBy(i => i.SortOrder).FirstOrDefault();

    public long BuyFromCharacter(ShopItem? matching, int referencePriceCp, int quantity, DateTimeOffset now)
    {
        EnsureOpen();
        if (referencePriceCp < 0 || quantity < 1)
        {
            throw DomainException.RuleViolation(Strings.ShopPriceOrQuantityInvalid);
        }

        matching?.ReturnStock(quantity);
        UpdatedAt = now;
        return (long)referencePriceCp * quantity * BuybackPercent / 100;
    }

    private static string NormalizeName(string name)
    {
        var trimmed = (name ?? string.Empty).Trim();
        if (trimmed.Length is 0 or > NameMaxLength)
        {
            throw DomainException.RuleViolation(string.Format(Strings.ShopNameLength, NameMaxLength));
        }

        return trimmed;
    }

    private static string? NormalizeDescription(string? description)
    {
        var trimmed = description?.Trim();
        if (trimmed is { Length: > DescriptionMaxLength })
        {
            throw DomainException.RuleViolation(string.Format(Strings.DescriptionTooLong, DescriptionMaxLength));
        }

        return string.IsNullOrEmpty(trimmed) ? null : trimmed;
    }

    private static int ValidateBuyback(int percent) => percent is >= 0 and <= 100
        ? percent
        : throw DomainException.RuleViolation(Strings.ShopBuybackRange);
}

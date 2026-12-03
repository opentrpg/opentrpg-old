using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Resources;

namespace OpenTrpg.Core.Domain.Catalog;

public sealed class ItemTemplate : EntityBase
{
    public const int NameMaxLength = 200;

    private ItemTemplate()
    {
    }

    public Guid? CampaignId { get; private set; }

    public string? Index { get; private set; }

    public string Source { get; private set; } = string.Empty;

    public string Name { get; private set; } = string.Empty;

    public string Category { get; private set; } = string.Empty;

    public string Subcategory { get; private set; } = string.Empty;

    public int? Cost { get; private set; }

    public decimal? Weight { get; private set; }

    public IReadOnlyList<string> Description { get; private set; } = [];

    public string SystemJson { get; private set; } = "{}";

    public string SystemTags { get; private set; } = string.Empty;

    public string LocalizedJson { get; private set; } = LocalizedText.Empty;

    public string SearchText { get; private set; } = string.Empty;

    public static IReadOnlyList<string> SearchFields { get; } = [nameof(Name)];

    public string? ProvenanceJson { get; private set; }

    public bool IsCatalog => CampaignId is null;

    public bool IsVisibleIn(Guid campaignId) => CampaignId is null || CampaignId == campaignId;

    public static ItemTemplate CreateCatalog(string source, string index, ItemTemplateData data, DateTimeOffset now)
    {
        var item = new ItemTemplate { Index = index, Source = source, CreatedAt = now };
        item.Apply(data);
        return item;
    }

    public static ItemTemplate CreateHomebrew(Guid campaignId, ItemTemplateData data, DateTimeOffset now)
    {
        var item = new ItemTemplate { CampaignId = campaignId, Source = CatalogSources.Homebrew, CreatedAt = now };
        item.Apply(data);
        return item;
    }

    public void UpdateHomebrew(ItemTemplateData data)
    {
        if (IsCatalog)
        {
            throw DomainException.RuleViolation(Strings.CatalogItemsReadOnly);
        }

        Apply(data);
    }

    public ItemTemplateData ToData() => new()
    {
        Name = Name,
        Category = Category,
        Subcategory = Subcategory,
        Cost = Cost,
        Weight = Weight,
        Description = Description,
        SystemJson = SystemJson,
        SystemTags = SystemTags,
        LocalizedJson = LocalizedJson,
        ProvenanceJson = ProvenanceJson,
    };

    public void UpdateCatalog(ItemTemplateData data)
    {
        if (!IsCatalog)
        {
            throw DomainException.RuleViolation(Strings.CatalogOnlyCatalogItemsUpdatable);
        }

        Apply(data);
    }

    public void OverrideDescription(IReadOnlyList<string> description)
    {
        if (!IsCatalog)
        {
            throw DomainException.RuleViolation(Strings.CatalogOnlyCatalogDescriptionOverridable);
        }

        Description = description;
    }

    private void Apply(ItemTemplateData data)
    {
        var name = data.Name.Trim();
        if (name.Length is 0 or > NameMaxLength)
        {
            throw DomainException.RuleViolation(string.Format(Strings.NameLength, NameMaxLength));
        }

        if (!ItemCategoryKey.IsValid(data.Category))
        {
            throw DomainException.RuleViolation(Strings.CatalogItemCategoryInvalid);
        }

        Name = name;
        Category = data.Category;
        Subcategory = data.Subcategory;
        Cost = data.Cost;
        Weight = data.Weight;
        LocalizedJson = data.LocalizedJson;
        ProvenanceJson = data.ProvenanceJson;
        Description = data.Description;
        SystemJson = string.IsNullOrWhiteSpace(data.SystemJson) ? "{}" : data.SystemJson;
        SystemTags = data.SystemTags;
        SearchText = CatalogSearchText.Compose(SearchFields, [Name], LocalizedJson);
    }
}

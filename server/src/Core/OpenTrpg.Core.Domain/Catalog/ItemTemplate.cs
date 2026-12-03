using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Items;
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

    public ItemCategory Category { get; private set; }

    public string Subcategory { get; private set; } = string.Empty;

    public ItemRarity? Rarity { get; private set; }

    public bool RequiresAttunement { get; private set; }

    public int? Cost { get; private set; }

    public decimal? WeightLb { get; private set; }

    public string? DamageDice { get; private set; }

    public string? DamageType { get; private set; }

    public string? VersatileDice { get; private set; }

    public IReadOnlyList<string> Properties { get; private set; } = [];

    public string PropertyTags { get; private set; } = string.Empty;

    public int? RangeNormal { get; private set; }

    public int? RangeLong { get; private set; }

    public int? ArmorClassBase { get; private set; }

    public bool? AddDexModifier { get; private set; }

    public int? MaxDexBonus { get; private set; }

    public int? StrengthMinimum { get; private set; }

    public bool StealthDisadvantage { get; private set; }

    public IReadOnlyList<string> Description { get; private set; } = [];

    public IReadOnlyList<string> Effects { get; private set; } = [];

    public IReadOnlyList<ItemModifier> Modifiers { get; private set; } = [];

    public string? SystemDataJson { get; private set; }

    public string? LocalizedNamesJson { get; private set; }

    public bool IsSrd => CampaignId is null;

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
        if (IsSrd)
        {
            throw DomainException.RuleViolation(Strings.CatalogSrdItemsReadOnly);
        }

        Apply(data);
    }

    public ItemTemplateData ToData() => new()
    {
        Name = Name,
        Category = Category,
        Subcategory = Subcategory,
        Rarity = Rarity,
        RequiresAttunement = RequiresAttunement,
        Cost = Cost,
        WeightLb = WeightLb,
        DamageDice = DamageDice,
        DamageType = DamageType,
        VersatileDice = VersatileDice,
        Properties = Properties,
        RangeNormal = RangeNormal,
        RangeLong = RangeLong,
        ArmorClassBase = ArmorClassBase,
        AddDexModifier = AddDexModifier,
        MaxDexBonus = MaxDexBonus,
        StrengthMinimum = StrengthMinimum,
        StealthDisadvantage = StealthDisadvantage,
        Description = Description,
        Effects = Effects,
        Modifiers = Modifiers,
        SystemDataJson = SystemDataJson,
        LocalizedNamesJson = LocalizedNamesJson,
    };

    public void UpdateSrd(ItemTemplateData data)
    {
        if (!IsSrd)
        {
            throw DomainException.RuleViolation(Strings.CatalogOnlySrdItemsUpdatable);
        }

        Apply(data);
    }

    public void OverrideDescription(IReadOnlyList<string> description)
    {
        if (!IsSrd)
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

        if (!Enum.IsDefined(data.Category) || (data.Rarity is { } rarity && !Enum.IsDefined(rarity)))
        {
            throw DomainException.RuleViolation(Strings.CatalogItemCategoryOrRarityInvalid);
        }

        var modifiers = ItemModifier.NormalizeAll(data.Modifiers) ?? [];

        Name = name;
        Category = data.Category;
        Subcategory = data.Subcategory;
        Rarity = data.Rarity;
        RequiresAttunement = data.RequiresAttunement;
        Cost = data.Cost;
        WeightLb = data.WeightLb;
        DamageDice = data.DamageDice;
        DamageType = data.DamageType;
        VersatileDice = data.VersatileDice;
        Properties = data.Properties;
        PropertyTags = TagsOf(data.Properties);
        RangeNormal = data.RangeNormal;
        RangeLong = data.RangeLong;
        ArmorClassBase = data.ArmorClassBase;
        AddDexModifier = data.AddDexModifier;
        MaxDexBonus = data.MaxDexBonus;
        StrengthMinimum = data.StrengthMinimum;
        StealthDisadvantage = data.StealthDisadvantage;
        LocalizedNamesJson = data.LocalizedNamesJson;
        Description = data.Description;
        Effects = data.Effects;
        Modifiers = modifiers;
        SystemDataJson = data.SystemDataJson;
    }

    public static string TagsOf(IEnumerable<string> properties)
    {
        var tags = properties.Select(p => p.Trim().ToLowerInvariant()).Where(p => p.Length > 0).Distinct(StringComparer.Ordinal).ToList();
        return tags.Count == 0 ? string.Empty : $"|{string.Join('|', tags)}|";
    }

    public static string TagOf(string property) => $"|{property.Trim().ToLowerInvariant()}|";
}

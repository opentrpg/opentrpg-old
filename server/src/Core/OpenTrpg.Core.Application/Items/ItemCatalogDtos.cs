using OpenTrpg.Core.Domain.Catalog;

namespace OpenTrpg.Core.Application.Items;

public static class ItemSources
{
    public const string Homebrew = CatalogSources.Homebrew;

    public static string Of(ItemTemplate item) => item.IsSrd ? item.Source : Homebrew;
}

public sealed record ItemSummaryDto(
    Guid Id,
    string? Index,
    string Name,
    string Category,
    string Subcategory,
    int? Cost,
    decimal? Weight,
    string Source,
    ItemSummarySystemDto System)
{
    public IReadOnlyDictionary<string, string>? LocalizedNames { get; init; }

    public static ItemSummaryDto From(ItemTemplate i) => new(
        i.Id, i.Index, i.Name, i.Category.ToString(), i.Subcategory, i.Cost, i.WeightLb, ItemSources.Of(i),
        new ItemSummarySystemDto(i.Rarity?.ToString(), i.RequiresAttunement))
    {
        LocalizedNames = CatalogLocalizedNames.Parse(i.LocalizedNamesJson),
    };
}

public sealed record ItemDetailDto(
    Guid Id,
    Guid? CampaignId,
    string? Index,
    string Name,
    string Category,
    string Subcategory,
    int? Cost,
    decimal? Weight,
    IReadOnlyList<string> Description,
    bool IsSrd,
    DateTimeOffset CreatedAt,
    string Source,
    ItemSystemDto System)
{
    public IReadOnlyDictionary<string, string>? LocalizedNames { get; init; }

    public static ItemDetailDto From(ItemTemplate i) => new(
        i.Id, i.CampaignId, i.Index, i.Name, i.Category.ToString(), i.Subcategory, i.Cost, i.WeightLb, i.Description, i.IsSrd, i.CreatedAt,
        ItemSources.Of(i), ItemSystemDto.From(i.ToData(), i.SystemDataJson))
    {
        LocalizedNames = CatalogLocalizedNames.Parse(i.LocalizedNamesJson),
    };
}

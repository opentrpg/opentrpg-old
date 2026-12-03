using System.Text.Json.Nodes;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;

namespace OpenTrpg.Core.Application.Items;

public static class ItemSources
{
    public const string Homebrew = CatalogSources.Homebrew;

    public static string Of(ItemTemplate item) => item.IsCatalog ? item.Source : Homebrew;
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
    JsonObject System)
{
    public IReadOnlyDictionary<string, string>? LocalizedNames { get; init; }

    public static ItemSummaryDto From(ItemTemplate i, IItemSystem items) => new(
        i.Id, i.Index, i.Name, i.Category.ToString(), i.Subcategory, i.Cost, i.WeightLb, ItemSources.Of(i), items.DescribeSummary(i))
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
    bool IsCatalog,
    DateTimeOffset CreatedAt,
    string Source,
    JsonObject System)
{
    public IReadOnlyDictionary<string, string>? LocalizedNames { get; init; }

    public static ItemDetailDto From(ItemTemplate i, IItemSystem items) => new(
        i.Id, i.CampaignId, i.Index, i.Name, i.Category.ToString(), i.Subcategory, i.Cost, i.WeightLb, i.Description, i.IsCatalog, i.CreatedAt,
        ItemSources.Of(i), items.DescribeTemplate(i))
    {
        LocalizedNames = CatalogLocalizedNames.Parse(i.LocalizedNamesJson),
    };

    public ItemDetailDto WithoutNullSystemValues() => this with { System = SystemData.WithoutNulls(System) };
}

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
    public string Language { get; init; } = LocalizedText.DefaultLanguage;

    public IReadOnlyDictionary<string, object?>? Original { get; init; }

    public CatalogProvenance? Provenance { get; init; }

    public static ItemSummaryDto From(ItemTemplate i, IItemSystem items, ContentTexts texts)
    {
        var t = texts.For(i.Source, i.LocalizedJson);
        return new(i.Id, i.Index, t.Text("name", i.Name), i.Category, t.Text("subcategory", i.Subcategory), i.Cost, i.Weight, ItemSources.Of(i), items.DescribeSummary(i, texts))
        {
            Provenance = CatalogProvenance.Parse(i.ProvenanceJson),
            Language = t.Language,
            Original = t.Original,
        };
    }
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
    public string Language { get; init; } = LocalizedText.DefaultLanguage;

    public IReadOnlyDictionary<string, object?>? Original { get; init; }

    public CatalogProvenance? Provenance { get; init; }

    public static ItemDetailDto From(ItemTemplate i, IItemSystem items, ContentTexts texts)
    {
        var t = texts.For(i.Source, i.LocalizedJson);
        return new(
            i.Id, i.CampaignId, i.Index, t.Text("name", i.Name), i.Category, t.Text("subcategory", i.Subcategory), i.Cost, i.Weight,
            t.Paragraphs("description", i.Description), i.IsCatalog, i.CreatedAt, ItemSources.Of(i), items.DescribeTemplate(i, texts))
        {
            Provenance = CatalogProvenance.Parse(i.ProvenanceJson),
            Language = t.Language,
            Original = t.Original,
        };
    }

    public ItemDetailDto WithoutNullSystemValues() => this with { System = SystemData.WithoutNulls(System) };
}

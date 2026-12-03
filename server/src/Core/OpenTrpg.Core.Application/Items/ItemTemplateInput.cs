using System.Text.Json.Nodes;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Domain.Catalog;

namespace OpenTrpg.Core.Application.Items;

public sealed record ItemTemplateInput
{
    public string Name { get; init; } = string.Empty;

    public string Category { get; init; } = string.Empty;

    public string? Subcategory { get; init; }

    public int? Cost { get; init; }

    public decimal? Weight { get; init; }

    public IReadOnlyList<string>? Description { get; init; }

    public JsonObject? System { get; init; }

    public static ItemTemplateInput From(ItemTemplate template, IItemSystem items)
    {
        ArgumentNullException.ThrowIfNull(template);
        ArgumentNullException.ThrowIfNull(items);
        return new()
        {
            Name = template.Name,
            Category = template.Category.ToString(),
            Subcategory = template.Subcategory,
            Cost = template.Cost,
            Weight = template.WeightLb,
            Description = template.Description,
            System = items.DescribeTemplate(template),
        };
    }

    public ItemTemplateData ToData(IItemSystem items)
    {
        ArgumentNullException.ThrowIfNull(items);
        var system = items.NormalizeTemplate(System);
        return new()
        {
            Name = Name.Trim(),
            Category = EnumNames.Parse<ItemCategory>(Category),
            Subcategory = Subcategory?.Trim() ?? string.Empty,
            Cost = Cost,
            WeightLb = Weight,
            Description = Clean(Description),
            SystemJson = system.Json,
            SystemTags = system.Tags,
        };
    }

    private static string[] Clean(IReadOnlyList<string>? values) =>
        (values ?? []).Where(v => !string.IsNullOrWhiteSpace(v)).Select(v => v.Trim()).ToArray();
}

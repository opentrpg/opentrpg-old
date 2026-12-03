namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed record ItemCategoryFilter(string Category, string? Subcategory = null);

public sealed record GrantGroup(string Key, IReadOnlyList<OriginOption> Fixed, int Choose, IReadOnlyList<OriginOption> From)
{
    public string? Label { get; init; }

    public System.Text.Json.Nodes.JsonObject? Localized { get; init; }

    public ItemCategoryFilter? FromCategory { get; init; }

    public static IReadOnlyList<GrantGroup> Normalize(IReadOnlyList<GrantGroup>? groups) =>
        (groups ?? []).Where(g => g is not null && !string.IsNullOrEmpty(g.Key)).Select(g => g with { Fixed = g.Fixed ?? [], From = g.From ?? [] }).ToList();
}

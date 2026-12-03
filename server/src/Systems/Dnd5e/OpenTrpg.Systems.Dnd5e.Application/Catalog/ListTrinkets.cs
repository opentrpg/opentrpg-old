using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;

namespace OpenTrpg.Systems.Dnd5e.Application.Catalog;

public sealed record TrinketDto(int Roll, Guid TemplateId, string Index, string Name, string Description);

public sealed class ListTrinketsHandler(ICatalogRepository catalog)
{
    public async Task<IReadOnlyList<TrinketDto>> HandleAsync(CancellationToken cancellationToken = default)
    {
        var entries = await catalog.ListTrinketsAsync(cancellationToken);
        if (entries.Count == 0)
        {
            return [];
        }

        var items = (await catalog.ListCatalogItemsByIndexAsync(entries.Select(e => e.ItemIndex).Distinct().ToList(), cancellationToken))
            .GroupBy(i => i.Index!, StringComparer.Ordinal)
            .ToDictionary(g => g.Key, g => g.First(), StringComparer.Ordinal);

        return entries
            .Where(e => items.ContainsKey(e.ItemIndex))
            .Select(e =>
            {
                var item = items[e.ItemIndex];
                return new TrinketDto(e.Roll, item.Id, e.ItemIndex, item.Name, string.Join("\n\n", item.Description));
            })
            .ToList();
    }
}

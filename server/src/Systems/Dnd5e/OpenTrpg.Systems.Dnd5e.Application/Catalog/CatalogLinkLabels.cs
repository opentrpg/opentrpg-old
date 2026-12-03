using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Application.Catalog;

public sealed class CatalogLinkLabels(ICatalogRepository catalog)
{
    public async Task<IReadOnlyList<string>> LabelAsync(IReadOnlyList<string> texts, CancellationToken cancellationToken = default)
    {
        var targets = texts.SelectMany(CatalogLinks.Labelless).Distinct().ToList();
        if (targets.Count == 0)
        {
            return texts;
        }

        var names = new Dictionary<CatalogLinkTarget, string>();
        foreach (var group in targets.GroupBy(t => t.Type, StringComparer.Ordinal))
        {
            var found = await catalog.ListLinkNamesAsync(group.Key, group.Select(t => t.Index).ToList(), cancellationToken);
            foreach (var (index, name) in found)
            {
                names[new CatalogLinkTarget(group.Key, index)] = name;
            }
        }

        return texts.Select(t => CatalogLinks.WithLabels(t, target => names.GetValueOrDefault(target))).ToList();
    }
}

using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Application.Catalog;

public sealed record CatalogLinkText(string Text, string? OriginalLanguage = null);

public sealed class CatalogLinkLabels(ICatalogRepository catalog, IContentTextSource contentTexts)
{
    public async Task<IReadOnlyList<string>> LabelAsync(IReadOnlyList<CatalogLinkText> texts, CancellationToken cancellationToken = default)
    {
        var targets = texts.SelectMany(t => CatalogLinks.Labelless(t.Text)).Distinct().ToList();
        if (targets.Count == 0)
        {
            return texts.Select(t => t.Text).ToList();
        }

        var names = new Dictionary<CatalogLinkTarget, CatalogLinkName>();
        foreach (var group in targets.GroupBy(t => t.Type, StringComparer.Ordinal))
        {
            var found = await catalog.ListLinkNamesAsync(group.Key, group.Select(t => t.Index).ToList(), cancellationToken);
            foreach (var (index, name) in found)
            {
                names[new CatalogLinkTarget(group.Key, index)] = name;
            }
        }

        var requested = await contentTexts.GetAsync(cancellationToken);
        return texts.Select(t =>
        {
            var resolver = t.OriginalLanguage is { } language ? requested.In([language]) : requested;
            return CatalogLinks.WithLabels(t.Text, target => Name(resolver, target, names.GetValueOrDefault(target)));
        }).ToList();
    }

    private static string? Name(ContentTexts texts, CatalogLinkTarget target, CatalogLinkName? name) =>
        name is null ? null : texts.For(name.Source, name.LocalizedJson).Text(target.Type == CatalogLinks.Rule ? "title" : "name", name.Name);
}

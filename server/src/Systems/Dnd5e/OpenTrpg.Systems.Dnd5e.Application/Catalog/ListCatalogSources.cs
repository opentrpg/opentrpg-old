using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Application.Catalog;

public sealed class ListCatalogSourcesHandler(IContentPackImporter importer, CatalogScopeContext scope, IContentTextSource texts)
{
    public const string SrdName = Dnd5eCatalogSources.SrdName;

    public async Task<IReadOnlyList<CatalogSourceDto>> HandleAsync(CancellationToken cancellationToken = default)
    {
        var current = scope.Current is { CampaignId: not null } campaignScope ? campaignScope : null;
        var resolved = await texts.GetAsync(cancellationToken);
        var packs = (await importer.ListAsync(cancellationToken))
            .Where(p => p.SystemId == Dnd5eCatalogSources.SystemId)
            .OrderByDescending(p => p.IsBase)
            .ThenBy(p => p.Name, StringComparer.CurrentCultureIgnoreCase)
            .ThenBy(p => p.Id, StringComparer.Ordinal)
            .Select(p =>
            {
                var t = resolved.For(p.Id, p.LocalizedJson);
                return new CatalogSourceDto(p.Id, t.Text("name", p.Name), p.IsBase ? null : p.Version)
                {
                    IsBase = p.IsBase,
                    Enabled = current is null ? null : p.IsBase || current.Allows(p.Id),
                    Language = t.Language,
                    Original = t.Original,
                };
            })
            .ToList();
        if (packs.All(p => p.Id != Dnd5eCatalogSources.Srd))
        {
            packs.Insert(0, new CatalogSourceDto(Dnd5eCatalogSources.Srd, SrdName, null) { IsBase = true, Enabled = current is null ? null : true });
        }

        return packs;
    }
}

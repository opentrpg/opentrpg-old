using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;

namespace OpenTrpg.Systems.Dnd5e.Application.Catalog;

public sealed class ListRacesHandler(ICatalogRepository catalog, IContentTextSource texts)
{
    public async Task<IReadOnlyList<RaceSummaryDto>> HandleAsync(CancellationToken cancellationToken = default)
    {
        var subraces = (await catalog.ListAllSubracesAsync(cancellationToken)).ToLookup(s => s.RaceIndex, StringComparer.Ordinal);
        var resolved = await texts.GetAsync(cancellationToken);
        return (await catalog.ListRacesAsync(cancellationToken))
            .Select(r =>
            {
                var t = resolved.For(r.Source, r.LocalizedJson);
                return new RaceSummaryDto(
                    r.Index,
                    t.Text("name", r.Name),
                    r.Speed,
                    r.Size,
                    CatalogJson.AbilityBonuses(r.AbilityBonusesJson),
                    r.SubraceIndexes.Concat(subraces[r.Index].Select(s => s.Index)).Distinct(StringComparer.Ordinal).ToList(),
                    r.Source)
                {
                    Provenance = CatalogProvenance.Parse(r.ProvenanceJson),
                    Language = t.Language,
                    Original = t.Original,
                };
            })
            .ToList();
    }
}

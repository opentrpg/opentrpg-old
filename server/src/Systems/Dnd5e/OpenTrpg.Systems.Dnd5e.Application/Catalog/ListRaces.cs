using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Application;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;

namespace OpenTrpg.Systems.Dnd5e.Application.Catalog;

public sealed class ListRacesHandler(ICatalogRepository catalog)
{
    public async Task<IReadOnlyList<RaceSummaryDto>> HandleAsync(CancellationToken cancellationToken = default)
    {
        var subraces = (await catalog.ListAllSubracesAsync(cancellationToken)).ToLookup(s => s.RaceIndex, StringComparer.Ordinal);
        return (await catalog.ListRacesAsync(cancellationToken))
            .Select(r => new RaceSummaryDto(
                r.Index,
                r.Name,
                r.Speed,
                r.Size,
                CatalogJson.AbilityBonuses(r.AbilityBonusesJson),
                r.SubraceIndexes.Concat(subraces[r.Index].Select(s => s.Index)).Distinct(StringComparer.Ordinal).ToList(),
                r.Source)
            {
                LocalizedNames = CatalogLocalizedNames.Parse(r.LocalizedNamesJson),
                Provenance = CatalogProvenance.Parse(r.ProvenanceJson),
            })
            .ToList();
    }
}

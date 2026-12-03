using Microsoft.EntityFrameworkCore;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class Dnd5eCatalogSystem
{
    private async Task<IReadOnlySet<string>> CounterKeysAsync(List<string> reach, string ownId, CancellationToken cancellationToken)
    {
        var json = await db.Set<OptionDefinition>().AsNoTracking()
            .Where(x => x.CountersJson != null && reach.Contains(x.Source) && x.Source != ownId)
            .Select(x => x.CountersJson)
            .ToListAsync(cancellationToken);
        json.AddRange(await db.Set<FeatureDefinition>().AsNoTracking()
            .Where(x => x.CountersJson != null && reach.Contains(x.Source) && x.Source != ownId)
            .Select(x => x.CountersJson)
            .ToListAsync(cancellationToken));
        json.AddRange(await db.Set<TraitDefinition>().AsNoTracking()
            .Where(x => x.CountersJson != null && reach.Contains(x.Source) && x.Source != ownId)
            .Select(x => x.CountersJson)
            .ToListAsync(cancellationToken));
        return ContentPackValidator.CounterKeysOf(json);
    }
}

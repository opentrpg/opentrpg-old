using Microsoft.EntityFrameworkCore;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Infrastructure.Persistence;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using ElementMap = System.Collections.Generic.Dictionary<string, System.Collections.Generic.Dictionary<string, OpenTrpg.Core.Domain.Catalog.ContentPackElement>>;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal static class PackSnapshots
{
    private const string None = "[]";

    public static async Task WriteAsync(AppDbContext db, IReadOnlyDictionary<Guid, List<ContentSnapshot>> added, ElementMap current, CancellationToken cancellationToken)
    {
        var ids = added.Where(a => a.Value.Count > 0).Select(a => a.Key).ToList();
        var rows = await db.Set<Dnd5eCharacter>().AsNoTracking()
            .Where(c => c.ContentSnapshotsJson != None || ids.Contains(c.Id))
            .Select(c => new { c.Id, c.ContentSnapshotsJson })
            .ToListAsync(cancellationToken);
        foreach (var row in rows)
        {
            var merged = ContentSnapshotList.Merge(ContentSnapshotList.Parse(row.ContentSnapshotsJson), added.GetValueOrDefault(row.Id) ?? [])
                .Where(s => ContentPackElements.Find(current, s.Type, s.Index)?.Hash != s.Hash);
            var json = ContentSnapshotList.Serialize(merged);
            if (json != row.ContentSnapshotsJson)
            {
                await db.Set<Dnd5eCharacter>().Where(c => c.Id == row.Id).ExecuteUpdateAsync(s => s.SetProperty(c => c.ContentSnapshotsJson, json), cancellationToken);
            }
        }
    }
}

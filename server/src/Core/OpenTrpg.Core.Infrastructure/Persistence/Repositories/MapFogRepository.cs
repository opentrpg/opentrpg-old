using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Domain.Maps;
using Microsoft.EntityFrameworkCore;

namespace OpenTrpg.Core.Infrastructure.Persistence.Repositories;

internal sealed class MapFogRepository(AppDbContext db) : IMapFogRepository
{
    public Task<MapFog?> FindAsync(Guid mapId, CancellationToken cancellationToken = default) =>
        db.MapFogs.FirstOrDefaultAsync(x => x.MapId == mapId, cancellationToken);

    public void Add(MapFog fog) => db.MapFogs.Add(fog);

    public void Remove(MapFog fog) => db.MapFogs.Remove(fog);
}

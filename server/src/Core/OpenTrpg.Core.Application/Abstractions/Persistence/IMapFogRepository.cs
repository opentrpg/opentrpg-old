using OpenTrpg.Core.Domain.Maps;

namespace OpenTrpg.Core.Application.Abstractions.Persistence;

public interface IMapFogRepository
{
    Task<MapFog?> FindAsync(Guid mapId, CancellationToken cancellationToken = default);

    void Add(MapFog fog);

    void Remove(MapFog fog);
}

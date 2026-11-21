using OpenTrpg.Core.Domain.Maps;

namespace OpenTrpg.Core.Application.Abstractions.Persistence;

public interface IMapFogRepository
{
    /// <summary>Tracked fog mask of the map, or null when it has none.</summary>
    Task<MapFog?> FindAsync(Guid mapId, CancellationToken cancellationToken = default);

    void Add(MapFog fog);

    void Remove(MapFog fog);
}

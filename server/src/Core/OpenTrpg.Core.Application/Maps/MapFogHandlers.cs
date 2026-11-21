using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Maps;

namespace OpenTrpg.Core.Application.Maps;

/// <param name="FogVersion">Revision of the mask just stored; clients compare it with <see cref="MapDto.FogVersion"/>.</param>
public sealed record MapFogVersionDto(int FogVersion);

public sealed record MapFogContent(byte[] Png, int Version)
{
    public string ETag => MapFogETag.For(Version);
}

/// <summary>Entity tag of a fog revision (<c>"fog-{revision}"</c>), sent on GET/PUT and checked with <c>If-Match</c>.</summary>
public static class MapFogETag
{
    public static string For(int revision) => $"\"fog-{revision}\"";

    /// <summary>
    /// Whether an <c>If-Match</c> header holds for the current state: absent means "last write wins";
    /// <c>*</c> matches when the map has fog; otherwise one of the listed tags must be the current one
    /// (weak tags compared by their opaque value).
    /// </summary>
    public static bool Matches(string? ifMatch, Map map)
    {
        if (string.IsNullOrWhiteSpace(ifMatch))
        {
            return true;
        }

        if (!map.HasFog)
        {
            return false;
        }

        var current = For(map.FogRevision);
        foreach (var raw in ifMatch.Split(',', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries))
        {
            var tag = raw.StartsWith("W/", StringComparison.Ordinal) ? raw[2..] : raw;
            if (tag == "*" || tag == current)
            {
                return true;
            }
        }

        return false;
    }
}

/// <summary>The fog mask of a map, for every member who can see the map. 404 when it has none.</summary>
public sealed class GetMapFogHandler(MapLoader loader, IMapFogRepository fogs)
{
    public async Task<MapFogContent> HandleAsync(Guid currentUserId, Guid mapId, CancellationToken cancellationToken = default)
    {
        var map = (await loader.LoadAsync(mapId, currentUserId, cancellationToken)).Map;
        var fog = map.HasFog ? await fogs.FindAsync(mapId, cancellationToken) : null;
        return fog is null
            ? throw AppException.NotFound("Este mapa no tiene niebla.")
            : new MapFogContent(fog.Png, map.FogRevision);
    }
}

/// <summary>
/// A DM replaces the fog mask of a map (and turns the fog on if it was off). The mask must be an 8-bit
/// grayscale PNG with the aspect ratio of the map; <c>If-Match</c> with an older revision gives 412.
/// </summary>
public sealed class PutMapFogHandler(MapLoader loader, IMapFogRepository fogs, MapEventPublisher events, IUnitOfWork unitOfWork, IDateTimeProvider clock)
{
    public async Task<MapFogVersionDto> HandleAsync(Guid currentUserId, Guid mapId, byte[] png, string? ifMatch = null, CancellationToken cancellationToken = default)
    {
        var map = await loader.LoadForDmAsync(mapId, currentUserId, cancellationToken);
        if (!MapFogETag.Matches(ifMatch, map))
        {
            throw AppException.PreconditionFailed("La niebla ha cambiado desde que la cargaste. Vuelve a cargarla antes de guardar.");
        }

        var mask = FogMask.Decode(png);
        if (!mask.MatchesAspectOf(map.WidthPx, map.HeightPx))
        {
            throw AppException.Validation(
                "fog",
                $"La máscara de niebla ({mask.Width}×{mask.Height}) debe tener la misma proporción que el mapa ({map.WidthPx}×{map.HeightPx}).");
        }

        var fog = await fogs.FindAsync(mapId, cancellationToken);
        if (fog is null)
        {
            fogs.Add(MapFog.Create(mapId, png, mask.Width, mask.Height));
        }
        else
        {
            fog.Replace(png, mask.Width, mask.Height);
        }

        var now = clock.UtcNow;
        map.MarkFogChanged(now);
        await unitOfWork.SaveChangesAsync(cancellationToken);
        await events.FogUpdatedAsync(map, now, cancellationToken);
        return new MapFogVersionDto(map.FogRevision);
    }
}

/// <summary>A DM removes the fog of a map: everything becomes visible.</summary>
public sealed class DeleteMapFogHandler(MapLoader loader, IMapFogRepository fogs, MapEventPublisher events, IUnitOfWork unitOfWork, IDateTimeProvider clock)
{
    public async Task HandleAsync(Guid currentUserId, Guid mapId, CancellationToken cancellationToken = default)
    {
        var map = await loader.LoadForDmAsync(mapId, currentUserId, cancellationToken);
        if (await fogs.FindAsync(mapId, cancellationToken) is { } fog)
        {
            fogs.Remove(fog);
        }

        var hadFog = map.HasFog;
        var now = clock.UtcNow;
        if (hadFog)
        {
            map.RemoveFog(now);
        }

        await unitOfWork.SaveChangesAsync(cancellationToken);
        if (hadFog)
        {
            await events.FogUpdatedAsync(map, now, cancellationToken);
        }
    }
}

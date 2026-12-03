using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Maps;
using OpenTrpg.Core.Application.Resources;

namespace OpenTrpg.Core.Application.Maps;

public sealed record MapFogVersionDto(int FogVersion);

public sealed record MapFogContent(byte[] Png, int Version)
{
    public string ETag => MapFogETag.For(Version);
}

public static class MapFogETag
{
    public static string For(int revision) => $"\"fog-{revision}\"";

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

public sealed class GetMapFogHandler(MapLoader loader, IMapFogRepository fogs)
{
    public async Task<MapFogContent> HandleAsync(Guid currentUserId, Guid mapId, CancellationToken cancellationToken = default)
    {
        var map = (await loader.LoadAsync(mapId, currentUserId, cancellationToken)).Map;
        var fog = map.HasFog ? await fogs.FindAsync(mapId, cancellationToken) : null;
        return fog is null
            ? throw AppException.NotFound(Strings.MapHasNoFog)
            : new MapFogContent(fog.Png, map.FogRevision);
    }
}

public sealed class PutMapFogHandler(MapLoader loader, IMapFogRepository fogs, MapEventPublisher events, IUnitOfWork unitOfWork, IDateTimeProvider clock)
{
    public async Task<MapFogVersionDto> HandleAsync(Guid currentUserId, Guid mapId, byte[] png, string? ifMatch = null, CancellationToken cancellationToken = default)
    {
        var map = await loader.LoadForDmAsync(mapId, currentUserId, cancellationToken);
        if (!MapFogETag.Matches(ifMatch, map))
        {
            throw AppException.PreconditionFailed(Strings.MapFogStale);
        }

        var mask = FogMask.Decode(png);
        if (!mask.MatchesAspectOf(map.WidthPx, map.HeightPx))
        {
            throw AppException.Validation(
                "fog",
                string.Format(Strings.MapFogAspectMismatch, mask.Width, mask.Height, map.WidthPx, map.HeightPx));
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

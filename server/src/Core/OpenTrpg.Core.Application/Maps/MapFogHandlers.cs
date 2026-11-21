using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Files;
using OpenTrpg.Core.Domain.Maps;

namespace OpenTrpg.Core.Application.Maps;

/// <param name="FogVersion">Revision of the mask just stored; clients compare it with <see cref="MapDto.FogVersion"/>.</param>
public sealed record MapFogVersionDto(int FogVersion);

public sealed record MapFogContent(byte[] Png, int Version);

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

/// <summary>A DM replaces the fog mask of a map (and turns the fog on if it was off).</summary>
public sealed class PutMapFogHandler(MapLoader loader, IMapFogRepository fogs, IUnitOfWork unitOfWork, IDateTimeProvider clock)
{
    public async Task<MapFogVersionDto> HandleAsync(Guid currentUserId, Guid mapId, byte[] png, CancellationToken cancellationToken = default)
    {
        var map = await loader.LoadForDmAsync(mapId, currentUserId, cancellationToken);
        var size = ReadPngSize(png);

        var fog = await fogs.FindAsync(mapId, cancellationToken);
        if (fog is null)
        {
            fogs.Add(MapFog.Create(mapId, png, size.Width, size.Height));
        }
        else
        {
            fog.Replace(png, size.Width, size.Height);
        }

        map.MarkFogChanged(clock.UtcNow);
        await unitOfWork.SaveChangesAsync(cancellationToken);
        return new MapFogVersionDto(map.FogRevision);
    }

    private static ImageSize ReadPngSize(byte[] png)
    {
        const string message = "La niebla debe ser una imagen PNG.";
        if (!png.AsSpan().StartsWith(ImageHeaderReader.PngSignature))
        {
            throw AppException.Validation("fog", message);
        }

        using var stream = new MemoryStream(png, writable: false);
        var size = ImageHeaderReader.Read(stream, DetectedFileType.Png) ?? throw AppException.Validation("fog", message);
        return size.Width > MapFog.MaxSide || size.Height > MapFog.MaxSide
            ? throw AppException.Validation("fog", $"La máscara de niebla debe medir como mucho {MapFog.MaxSide} píxeles por lado.")
            : size;
    }
}

/// <summary>A DM removes the fog of a map: everything becomes visible.</summary>
public sealed class DeleteMapFogHandler(MapLoader loader, IMapFogRepository fogs, IUnitOfWork unitOfWork, IDateTimeProvider clock)
{
    public async Task HandleAsync(Guid currentUserId, Guid mapId, CancellationToken cancellationToken = default)
    {
        var map = await loader.LoadForDmAsync(mapId, currentUserId, cancellationToken);
        if (await fogs.FindAsync(mapId, cancellationToken) is { } fog)
        {
            fogs.Remove(fog);
        }

        if (map.HasFog)
        {
            map.RemoveFog(clock.UtcNow);
        }

        await unitOfWork.SaveChangesAsync(cancellationToken);
    }
}

using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Files;
using OpenTrpg.Core.Domain.Campaigns;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Files;
using OpenTrpg.Core.Domain.Maps;
using OpenTrpg.Core.Application.Resources;

namespace OpenTrpg.Core.Application.Maps;

public static class MapErrors
{
    public static AppException MapNotFound() => AppException.NotFound(Strings.MapNotFound);
}

public sealed record LoadedMap(Map Map, CampaignRole Role)
{
    public bool IsDm => Role.IsAtLeast(CampaignRole.DM);
}

public sealed class MapLoader(IMapRepository maps, ICampaignAccess access, CampaignFileGuard fileGuard, ILoreRepository lore)
{
    public async Task<LoadedMap> LoadAsync(Guid mapId, Guid actorUserId, CancellationToken cancellationToken)
    {
        var map = await maps.GetWithPinsAsync(mapId, cancellationToken) ?? throw MapErrors.MapNotFound();
        var role = await access.GetRoleAsync(map.CampaignId, actorUserId, cancellationToken) ?? throw MapErrors.MapNotFound();
        var loaded = new LoadedMap(map, role);
        return !loaded.IsDm && map.Visibility == ContentVisibility.DmOnly ? throw MapErrors.MapNotFound() : loaded;
    }

    public async Task<Map> LoadForDmAsync(Guid mapId, Guid actorUserId, CancellationToken cancellationToken)
    {
        var loaded = await LoadAsync(mapId, actorUserId, cancellationToken);
        return loaded.IsDm ? loaded.Map : throw AppException.Forbidden(Strings.MapOnlyDmCanManage);
    }

    public async Task<StoredFile> RequireImageAsync(Guid campaignId, Guid fileId, CancellationToken cancellationToken)
    {
        var file = await fileGuard.RequireAsync(
            campaignId, fileId, FileKind.MapImage, "fileId", Strings.MapImageInvalid, imageOnly: true, cancellationToken);
        return file.WidthPx is null || file.HeightPx is null
            ? throw AppException.Validation("fileId", Strings.MapImageSizeUnreadable)
            : file;
    }

    public async Task EnsureLinkedMapAsync(Guid campaignId, Guid linkedMapId, CancellationToken cancellationToken)
    {
        var all = await maps.ListByCampaignAsync(campaignId, playersOnly: false, cancellationToken);
        if (!all.Any(m => m.Id == linkedMapId))
        {
            throw AppException.Validation("linkedMapId", Strings.MapPinTargetNotFound);
        }
    }

    public async Task<IReadOnlySet<Guid>?> VisibleMapIdsAsync(LoadedMap loaded, CancellationToken cancellationToken)
    {
        if (loaded.IsDm)
        {
            return null;
        }

        var visible = await maps.ListByCampaignAsync(loaded.Map.CampaignId, playersOnly: true, cancellationToken);
        return visible.Select(m => m.Id).ToHashSet();
    }

    public async Task EnsureLoreEntryAsync(Guid campaignId, Guid loreEntryId, CancellationToken cancellationToken)
    {
        if (await lore.FindInCampaignAsync(campaignId, loreEntryId, cancellationToken) is null)
        {
            throw AppException.Validation("loreEntryId", Strings.MapLoreEntryNotFound);
        }
    }

    public static MapDto ToDto(Map map, bool viewerIsDm, IReadOnlySet<Guid>? visibleMapIds = null, FogMask? fog = null) => new(
        map.Id,
        map.CampaignId,
        map.Name,
        map.FileId,
        FileUrls.For(map.FileId),
        map.WidthPx,
        map.HeightPx,
        map.Visibility.ToString(),
        map.SortOrder,
        map.CreatedAt,
        map.Pins
            .Where(p => viewerIsDm || p.Visibility == ContentVisibility.Players)
            .Where(p => viewerIsDm || fog is null || !fog.Hides(p.X, p.Y))
            .OrderBy(p => p.CreatedAt)
            .ThenBy(p => p.Id)
            .Select(p => MapPinDto.From(p, visibleMapIds))
            .ToList(),
        map.FogVersion);
}

public sealed class ListMapsHandler(ICampaignAccess access, IMapRepository maps)
{
    public async Task<IReadOnlyList<MapSummaryDto>> HandleAsync(Guid currentUserId, Guid campaignId, CancellationToken cancellationToken = default)
    {
        var role = await access.RequireAsync(campaignId, currentUserId, CampaignRole.Player, cancellationToken);
        var list = await maps.ListByCampaignAsync(campaignId, playersOnly: !role.IsAtLeast(CampaignRole.DM), cancellationToken);
        return list.Select(MapSummaryDto.From).ToList();
    }
}

public sealed class CreateMapHandler(ICampaignAccess access, IMapRepository maps, IMapFogRepository fogs, MapLoader loader, MapEventPublisher events, IUnitOfWork unitOfWork, IDateTimeProvider clock)
{
    public async Task<MapDto> HandleAsync(Guid currentUserId, Guid campaignId, CreateMapRequest request, CancellationToken cancellationToken = default)
    {
        await access.RequireAsync(campaignId, currentUserId, CampaignRole.DM, cancellationToken);
        var file = await loader.RequireImageAsync(campaignId, request.FileId, cancellationToken);

        var map = Map.Create(
            campaignId,
            request.Name,
            file.Id,
            file.WidthPx!.Value,
            file.HeightPx!.Value,
            EnumNames.Parse<ContentVisibility>(request.Visibility),
            await maps.MaxSortOrderAsync(campaignId, cancellationToken) + 1,
            clock.UtcNow);
        maps.Add(map);
        if (request.StartCovered)
        {
            var (width, height) = FogMaskWriter.SizeFor(map.WidthPx, map.HeightPx);
            fogs.Add(MapFog.Create(map.Id, FogMaskWriter.Filled(width, height, FogMaskWriter.Covered), width, height));
            map.MarkFogChanged(map.CreatedAt);
        }

        await unitOfWork.SaveChangesAsync(cancellationToken);
        await events.MapUpdatedAsync(map, map.CreatedAt, cancellationToken);
        return MapLoader.ToDto(map, viewerIsDm: true);
    }
}

public sealed class GetMapHandler(MapLoader loader, IMapFogRepository fogs)
{
    public async Task<MapDto> HandleAsync(Guid currentUserId, Guid mapId, CancellationToken cancellationToken = default)
    {
        var loaded = await loader.LoadAsync(mapId, currentUserId, cancellationToken);
        FogMask? fog = null;
        if (!loaded.IsDm && loaded.Map.HasFog && await fogs.FindAsync(mapId, cancellationToken) is { } stored)
        {
            fog = FogMask.Decode(stored.Png);
        }

        return MapLoader.ToDto(loaded.Map, loaded.IsDm, await loader.VisibleMapIdsAsync(loaded, cancellationToken), fog);
    }
}

public sealed class UpdateMapHandler(MapLoader loader, FileCleanup cleanup, MapEventPublisher events, IUnitOfWork unitOfWork, IDateTimeProvider clock)
{
    public async Task<MapDto> HandleAsync(Guid currentUserId, Guid mapId, UpdateMapRequest request, CancellationToken cancellationToken = default)
    {
        var map = await loader.LoadForDmAsync(mapId, currentUserId, cancellationToken);
        var now = clock.UtcNow;

        StoredFile? newImage = null;
        if (request.FileId is { } fileId && fileId != map.FileId)
        {
            newImage = await loader.RequireImageAsync(map.CampaignId, fileId, cancellationToken);
        }

        var previousFileId = map.FileId;
        var playersSawIt = map.Visibility == ContentVisibility.Players;
        map.Update(
            request.Name,
            request.Visibility is null ? null : EnumNames.Parse<ContentVisibility>(request.Visibility),
            request.SortOrder,
            now);
        if (newImage is not null)
        {
            map.ReplaceImage(newImage.Id, newImage.WidthPx!.Value, newImage.HeightPx!.Value, now);
        }

        await unitOfWork.SaveChangesAsync(cancellationToken);
        if (newImage is not null)
        {
            await cleanup.ReleaseAsync([previousFileId], cancellationToken);
        }

        await events.MapUpdatedAsync(map.CampaignId, map.Id, playersSawIt || map.Visibility == ContentVisibility.Players, now, cancellationToken);
        return MapLoader.ToDto(map, viewerIsDm: true);
    }
}

public sealed class DeleteMapHandler(MapLoader loader, IMapRepository maps, FileCleanup cleanup, MapEventPublisher events, IUnitOfWork unitOfWork, IDateTimeProvider clock)
{
    public async Task HandleAsync(Guid currentUserId, Guid mapId, CancellationToken cancellationToken = default)
    {
        var map = await loader.LoadForDmAsync(mapId, currentUserId, cancellationToken);
        var fileId = map.FileId;
        maps.Remove(map);
        await unitOfWork.SaveChangesAsync(cancellationToken);
        await cleanup.ReleaseAsync([fileId], cancellationToken);
        await events.MapUpdatedAsync(map, clock.UtcNow, cancellationToken);
    }
}

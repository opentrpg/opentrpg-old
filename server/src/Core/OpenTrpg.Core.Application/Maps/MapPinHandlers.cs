using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Common;

namespace OpenTrpg.Core.Application.Maps;

public sealed class CreatePinHandler(MapLoader loader, MapEventPublisher events, IUnitOfWork unitOfWork, IDateTimeProvider clock)
{
    public async Task<MapPinDto> HandleAsync(Guid currentUserId, Guid mapId, CreatePinRequest request, CancellationToken cancellationToken = default)
    {
        var map = await loader.LoadForDmAsync(mapId, currentUserId, cancellationToken);
        if (request.LoreEntryId is { } loreId)
        {
            await loader.EnsureLoreEntryAsync(map.CampaignId, loreId, cancellationToken);
        }

        if (request.LinkedMapId is { } linkedId && linkedId != map.Id)
        {
            await loader.EnsureLinkedMapAsync(map.CampaignId, linkedId, cancellationToken);
        }

        var now = clock.UtcNow;
        var pin = map.AddPin(
            request.X!.Value,
            request.Y!.Value,
            request.Title ?? string.Empty,
            request.Note,
            request.Icon,
            request.Color,
            request.LoreEntryId,
            EnumNames.Parse<ContentVisibility>(request.Visibility),
            now,
            request.LabelOffsetX,
            request.LabelOffsetY,
            request.LinkedMapId);
        await unitOfWork.SaveChangesAsync(cancellationToken);
        await events.MapUpdatedAsync(map, now, cancellationToken, playersSee: pin.Visibility == ContentVisibility.Players);
        return MapPinDto.From(pin);
    }
}

public sealed class UpdatePinHandler(MapLoader loader, MapEventPublisher events, IUnitOfWork unitOfWork, IDateTimeProvider clock)
{
    public async Task<MapPinDto> HandleAsync(Guid currentUserId, Guid mapId, Guid pinId, UpdatePinRequest request, CancellationToken cancellationToken = default)
    {
        var map = await loader.LoadForDmAsync(mapId, currentUserId, cancellationToken);
        var playersSawIt = map.FindPin(pinId).Visibility == ContentVisibility.Players;
        if (request.LoreEntryId.IsSet && request.LoreEntryId.Value is { } loreId)
        {
            await loader.EnsureLoreEntryAsync(map.CampaignId, loreId, cancellationToken);
        }

        if (request.LinkedMapId.IsSet && request.LinkedMapId.Value is { } linkedId && linkedId != map.Id)
        {
            await loader.EnsureLinkedMapAsync(map.CampaignId, linkedId, cancellationToken);
        }

        var now = clock.UtcNow;
        var pin = map.UpdatePin(
            pinId,
            request.X,
            request.Y,
            request.Title,
            request.Note,
            request.Icon,
            (request.Color.IsSet, request.Color.Value),
            (request.LoreEntryId.IsSet, request.LoreEntryId.Value),
            request.Visibility is null ? null : EnumNames.Parse<ContentVisibility>(request.Visibility),
            now,
            request.LabelOffsetX,
            request.LabelOffsetY,
            (request.LinkedMapId.IsSet, request.LinkedMapId.Value));
        await unitOfWork.SaveChangesAsync(cancellationToken);
        await events.MapUpdatedAsync(map, now, cancellationToken, playersSee: playersSawIt || pin.Visibility == ContentVisibility.Players);
        return MapPinDto.From(pin);
    }
}

public sealed class DeletePinHandler(MapLoader loader, MapEventPublisher events, IUnitOfWork unitOfWork, IDateTimeProvider clock)
{
    public async Task HandleAsync(Guid currentUserId, Guid mapId, Guid pinId, CancellationToken cancellationToken = default)
    {
        var map = await loader.LoadForDmAsync(mapId, currentUserId, cancellationToken);
        var playersSawIt = map.FindPin(pinId).Visibility == ContentVisibility.Players;
        var now = clock.UtcNow;
        map.RemovePin(pinId, now);
        await unitOfWork.SaveChangesAsync(cancellationToken);
        await events.MapUpdatedAsync(map, now, cancellationToken, playersSee: playersSawIt);
    }
}

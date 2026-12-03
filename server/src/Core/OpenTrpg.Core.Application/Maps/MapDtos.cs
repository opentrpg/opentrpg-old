using OpenTrpg.Core.Application.Files;
using OpenTrpg.Core.Domain.Maps;

namespace OpenTrpg.Core.Application.Maps;

public sealed record MapPinDto(
    Guid Id,
    Guid MapId,
    double X,
    double Y,
    string Title,
    string? Note,
    string Icon,
    string? Color,
    Guid? LoreEntryId,
    string Visibility,
    DateTimeOffset CreatedAt,
    double? LabelOffsetX = null,
    double? LabelOffsetY = null,
    Guid? LinkedMapId = null)
{
    public static MapPinDto From(MapPin pin, IReadOnlySet<Guid>? visibleMapIds = null) => new(
        pin.Id,
        pin.MapId,
        pin.X,
        pin.Y,
        pin.Title,
        pin.Note.Length == 0 ? null : pin.Note,
        pin.Icon,
        pin.Color,
        pin.LoreEntryId,
        pin.Visibility.ToString(),
        pin.CreatedAt,
        pin.LabelOffsetX,
        pin.LabelOffsetY,
        pin.LinkedMapId is { } linked && (visibleMapIds is null || visibleMapIds.Contains(linked)) ? linked : null);
}

public sealed record MapSummaryDto(
    Guid Id,
    Guid CampaignId,
    string Name,
    Guid FileId,
    string Url,
    int WidthPx,
    int HeightPx,
    string Visibility,
    int SortOrder,
    DateTimeOffset CreatedAt,
    int? FogVersion = null)
{
    public static MapSummaryDto From(Map map) => new(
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
        map.FogVersion);
}

public sealed record MapDto(
    Guid Id,
    Guid CampaignId,
    string Name,
    Guid FileId,
    string Url,
    int WidthPx,
    int HeightPx,
    string Visibility,
    int SortOrder,
    DateTimeOffset CreatedAt,
    IReadOnlyList<MapPinDto> Pins,
    int? FogVersion = null);

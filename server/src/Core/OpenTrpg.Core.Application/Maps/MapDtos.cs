using OpenTrpg.Core.Application.Files;
using OpenTrpg.Core.Domain.Maps;

namespace OpenTrpg.Core.Application.Maps;

/// <param name="X">Relative horizontal position (0 = left edge, 1 = right edge).</param>
/// <param name="Y">Relative vertical position (0 = top edge, 1 = bottom edge).</param>
/// <param name="Note">Markdown text; null when empty.</param>
/// <param name="LabelOffsetX">Label offset from the pin, image-relative (-1..1); null = client default.</param>
/// <param name="LabelOffsetY">Label offset from the pin, image-relative (-1..1); null = client default.</param>
/// <param name="LinkedMapId">Map of the same campaign this pin leads to; null when none or not visible to the viewer.</param>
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
    /// <param name="visibleMapIds">Maps the viewer may open; null = all (DMs). A link to a hidden map is not revealed.</param>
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

/// <param name="Url">Relative download URL of the image: <c>/api/v1/files/{fileId}</c>.</param>
/// <param name="FogVersion">Revision of the fog mask (<c>GET /api/v1/maps/{id}/fog</c>); null when the map has no fog.</param>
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

/// <summary>A map with its pins (only the visible ones for players). <see cref="FogVersion"/> as in <see cref="MapSummaryDto"/>.</summary>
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

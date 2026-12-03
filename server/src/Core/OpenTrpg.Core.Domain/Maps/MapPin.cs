using System.Text.RegularExpressions;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Resources;

namespace OpenTrpg.Core.Domain.Maps;

public sealed partial class MapPin : EntityBase
{
    public const int TitleMaxLength = 100;
    public const int NoteMaxLength = 10_000;
    public const int ColorMaxLength = 9;

    private MapPin()
    {
    }

    public Guid MapId { get; private set; }

    public double X { get; private set; }

    public double Y { get; private set; }

    public double? LabelOffsetX { get; private set; }

    public double? LabelOffsetY { get; private set; }

    public string Title { get; private set; } = string.Empty;

    public string Note { get; private set; } = string.Empty;

    public string Icon { get; private set; } = "place";

    public string? Color { get; private set; }

    public Guid? LoreEntryId { get; private set; }

    public Guid? LinkedMapId { get; private set; }

    public ContentVisibility Visibility { get; private set; }

    public static bool IsValidColor(string? color) => color is not null && ColorPattern().IsMatch(color);

    public static bool IsValidLabelOffset(double? offset) => offset is null || offset is >= -1 and <= 1;

    internal static MapPin Create(
        Guid mapId,
        double x,
        double y,
        string title,
        string? note,
        string icon,
        string? color,
        Guid? loreEntryId,
        ContentVisibility visibility,
        DateTimeOffset now,
        double? labelOffsetX = null,
        double? labelOffsetY = null,
        Guid? linkedMapId = null)
    {
        var pin = new MapPin { MapId = mapId, CreatedAt = now };
        pin.Apply(x, y, title, note, icon, color, loreEntryId, visibility, labelOffsetX, labelOffsetY, linkedMapId);
        return pin;
    }

    internal void Apply(
        double x,
        double y,
        string title,
        string? note,
        string icon,
        string? color,
        Guid? loreEntryId,
        ContentVisibility visibility,
        double? labelOffsetX,
        double? labelOffsetY,
        Guid? linkedMapId)
    {
        if (double.IsNaN(x) || double.IsNaN(y) || x is < 0 or > 1 || y is < 0 or > 1)
        {
            throw DomainException.RuleViolation(Strings.MapPinCoordinatesRange);
        }

        if (!IsValidLabelOffset(labelOffsetX) || !IsValidLabelOffset(labelOffsetY))
        {
            throw DomainException.RuleViolation(Strings.MapPinLabelOffsetRange);
        }

        var trimmedTitle = (title ?? string.Empty).Trim();
        if (trimmedTitle.Length > TitleMaxLength)
        {
            throw DomainException.RuleViolation(string.Format(Strings.MapPinTitleTooLong, TitleMaxLength));
        }

        if (linkedMapId is { } linked && linked == MapId)
        {
            throw DomainException.RuleViolation(Strings.MapPinSelfLink);
        }

        if ((note ?? string.Empty).Length > NoteMaxLength)
        {
            throw DomainException.RuleViolation(string.Format(Strings.NoteTooLong, NoteMaxLength));
        }

        if (!MapPinIcons.IsValid(icon))
        {
            throw DomainException.RuleViolation(string.Format(Strings.MapPinIconInvalid, string.Join(", ", MapPinIcons.All)));
        }

        if (color is not null && !IsValidColor(color))
        {
            throw DomainException.RuleViolation(Strings.MapPinColorInvalid);
        }

        X = x;
        Y = y;
        LabelOffsetX = labelOffsetX;
        LabelOffsetY = labelOffsetY;
        Title = trimmedTitle;
        Note = note ?? string.Empty;
        Icon = icon;
        Color = color;
        LoreEntryId = loreEntryId;
        LinkedMapId = linkedMapId;
        Visibility = visibility;
    }

    [GeneratedRegex("^#([0-9A-Fa-f]{6}|[0-9A-Fa-f]{8})$")]
    private static partial Regex ColorPattern();
}

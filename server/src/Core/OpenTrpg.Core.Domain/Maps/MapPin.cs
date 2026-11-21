using System.Text.RegularExpressions;
using OpenTrpg.Core.Domain.Common;

namespace OpenTrpg.Core.Domain.Maps;

/// <summary>A marker on a map. <see cref="X"/> and <see cref="Y"/> are relative to the image (0 = left/top, 1 = right/bottom).</summary>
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

    /// <summary>
    /// Offset of the label (title + note) relative to <see cref="X"/>/<see cref="Y"/>, in the same
    /// image-relative units. <see langword="null"/> means the client picks its own default offset
    /// until the DM drags the label once.
    /// </summary>
    public double? LabelOffsetX { get; private set; }

    public double? LabelOffsetY { get; private set; }

    public string Title { get; private set; } = string.Empty;

    /// <summary>Markdown text, possibly empty.</summary>
    public string Note { get; private set; } = string.Empty;

    public string Icon { get; private set; } = "place";

    /// <summary>Hex color <c>#RRGGBB</c> or <c>#AARRGGBB</c>; null = the client's default for the icon.</summary>
    public string? Color { get; private set; }

    public Guid? LoreEntryId { get; private set; }

    /// <summary>Another map of the same campaign that this pin leads to (for example the map of the city it marks).</summary>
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

    /// <summary>Replaces every field; the caller merges partial updates beforehand. Validates before changing anything.</summary>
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
            throw DomainException.RuleViolation("Las coordenadas del pin deben estar entre 0 y 1.");
        }

        if (!IsValidLabelOffset(labelOffsetX) || !IsValidLabelOffset(labelOffsetY))
        {
            throw DomainException.RuleViolation("El desplazamiento de la etiqueta debe estar entre -1 y 1.");
        }

        // A pin may have no title: a marker whose meaning is obvious on the image needs no label.
        var trimmedTitle = (title ?? string.Empty).Trim();
        if (trimmedTitle.Length > TitleMaxLength)
        {
            throw DomainException.RuleViolation($"El título del pin no puede superar los {TitleMaxLength} caracteres.");
        }

        if (linkedMapId is { } linked && linked == MapId)
        {
            throw DomainException.RuleViolation("Un punto no puede llevar a su propio mapa.");
        }

        if ((note ?? string.Empty).Length > NoteMaxLength)
        {
            throw DomainException.RuleViolation($"La nota no puede superar los {NoteMaxLength} caracteres.");
        }

        if (!MapPinIcons.IsValid(icon))
        {
            throw DomainException.RuleViolation($"El icono debe ser uno de: {string.Join(", ", MapPinIcons.All)}.");
        }

        if (color is not null && !IsValidColor(color))
        {
            throw DomainException.RuleViolation("El color debe tener el formato #RRGGBB.");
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

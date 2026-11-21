using OpenTrpg.Core.Domain.Common;

namespace OpenTrpg.Core.Domain.Maps;

/// <summary>
/// Fog of war of a map: a grayscale PNG mask (255 = covered, 0 = revealed) stretched over the whole
/// map image. The server only stores it; clients paint and draw it. One per map at most.
/// </summary>
public sealed class MapFog
{
    public const int MaxBytes = 2 * 1024 * 1024;
    public const int MaxSide = 4096;

    private MapFog()
    {
    }

    public Guid MapId { get; private set; }

    public int WidthPx { get; private set; }

    public int HeightPx { get; private set; }

    public byte[] Png { get; private set; } = [];

    /// <summary>The caller checks that <paramref name="png"/> is a PNG of the given size.</summary>
    public static MapFog Create(Guid mapId, byte[] png, int widthPx, int heightPx)
    {
        var fog = new MapFog { MapId = mapId };
        fog.Replace(png, widthPx, heightPx);
        return fog;
    }

    public void Replace(byte[] png, int widthPx, int heightPx)
    {
        if (png.Length is 0 or > MaxBytes)
        {
            throw DomainException.RuleViolation($"La niebla no puede superar los {MaxBytes / (1024 * 1024)} MB.");
        }

        if (widthPx is < 1 or > MaxSide || heightPx is < 1 or > MaxSide)
        {
            throw DomainException.RuleViolation($"La máscara de niebla debe medir entre 1 y {MaxSide} píxeles por lado.");
        }

        Png = png;
        WidthPx = widthPx;
        HeightPx = heightPx;
    }
}

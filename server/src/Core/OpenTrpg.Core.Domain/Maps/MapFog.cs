using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Resources;

namespace OpenTrpg.Core.Domain.Maps;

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
            throw DomainException.RuleViolation(string.Format(Strings.MapFogTooLarge, MaxBytes / (1024 * 1024)));
        }

        if (widthPx is < 1 or > MaxSide || heightPx is < 1 or > MaxSide)
        {
            throw DomainException.RuleViolation(string.Format(Strings.MapFogMaskSize, MaxSide));
        }

        Png = png;
        WidthPx = widthPx;
        HeightPx = heightPx;
    }
}

using System.Globalization;

namespace OpenTrpg.Tools.SrdPack;

internal static class SrdClassColors
{
    public const double Lightness = 0.72;

    public const double Chroma = 0.10;

    private static readonly Dictionary<string, double?> Hues = new(StringComparer.Ordinal)
    {
        ["barbarian"] = 35,
        ["bard"] = 340,
        ["cleric"] = 85,
        ["druid"] = 135,
        ["fighter"] = 255,
        ["monk"] = 215,
        ["paladin"] = 100,
        ["ranger"] = 160,
        ["rogue"] = null,
        ["sorcerer"] = 20,
        ["warlock"] = 300,
        ["wizard"] = 265,
    };

    public static string? For(string classIndex) =>
        Hues.TryGetValue(classIndex, out var hue) ? Oklch(Lightness, hue is null ? 0 : Chroma, hue ?? 0) : null;

    private static string Oklch(double lightness, double chroma, double hue)
    {
        var rgb = new double[3];
        for (var attempt = 0; attempt < 60; attempt++)
        {
            var a = chroma * Math.Cos(hue * Math.PI / 180);
            var b = chroma * Math.Sin(hue * Math.PI / 180);
            var l = Math.Pow(lightness + (0.3963377774 * a) + (0.2158037573 * b), 3);
            var m = Math.Pow(lightness - (0.1055613458 * a) - (0.0638541728 * b), 3);
            var s = Math.Pow(lightness - (0.0894841775 * a) - (1.2914855480 * b), 3);
            rgb[0] = (4.0767416621 * l) - (3.3077115913 * m) + (0.2309699292 * s);
            rgb[1] = (-1.2684380046 * l) + (2.6097574011 * m) - (0.3413193965 * s);
            rgb[2] = (-0.0041960863 * l) - (0.7034186147 * m) + (1.7076147010 * s);
            if (rgb.All(v => v is >= -0.001 and <= 1.001))
            {
                break;
            }

            chroma *= 0.95;
        }

        return "#" + string.Concat(rgb.Select(v => ((int)Math.Round(Gamma(Math.Clamp(v, 0, 1)) * 255, MidpointRounding.ToEven)).ToString("X2", CultureInfo.InvariantCulture)));
    }

    private static double Gamma(double c) => c <= 0.0031308 ? 12.92 * c : (1.055 * Math.Pow(c, 1 / 2.4)) - 0.055;
}

using System.Buffers.Binary;
using System.IO.Compression;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Maps;

namespace OpenTrpg.Core.Application.Maps;

/// <summary>
/// A decoded fog of war mask: one byte per pixel, 0 = revealed and 255 = covered. Only 8-bit
/// grayscale PNG without interlacing is accepted (color type 0, bit depth 8); the decoder uses the
/// zlib of <see cref="System.IO.Compression"/> and undoes the five PNG row filters itself, so the
/// server needs no imaging library.
/// </summary>
public sealed class FogMask
{
    /// <summary>Coverage from which a point counts as hidden under the fog (inclusive).</summary>
    public const byte HiddenThreshold = 140;

    /// <summary>Maximum relative difference between the aspect ratio of the mask and the map's.</summary>
    public const double AspectTolerance = 0.02;

    public const string FormatMessage = "La niebla debe ser una imagen PNG en escala de grises de 8 bits, sin transparencia ni entrelazado.";

    private static ReadOnlySpan<byte> Signature => [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];

    private readonly byte[] _pixels;

    private FogMask(int width, int height, byte[] pixels)
    {
        Width = width;
        Height = height;
        _pixels = pixels;
    }

    public int Width { get; }

    public int Height { get; }

    /// <summary>Coverage (0..255) of the pixel row-major at <paramref name="x"/>, <paramref name="y"/>.</summary>
    public byte this[int x, int y] => _pixels[(y * Width) + x];

    /// <summary>
    /// Coverage at a point given in map-relative coordinates (0..1, as pins are stored). The mask is
    /// stretched over the whole map image, so the pixel is the one that contains the point.
    /// </summary>
    public byte CoverageAt(double relativeX, double relativeY)
    {
        var x = Math.Clamp((int)Math.Floor(relativeX * Width), 0, Width - 1);
        var y = Math.Clamp((int)Math.Floor(relativeY * Height), 0, Height - 1);
        return this[x, y];
    }

    public bool Hides(double relativeX, double relativeY) => CoverageAt(relativeX, relativeY) >= HiddenThreshold;

    /// <summary>Whether a mask of this size can cover a map of <paramref name="mapWidth"/> × <paramref name="mapHeight"/> without distortion (±2 %).</summary>
    public bool MatchesAspectOf(int mapWidth, int mapHeight)
    {
        var mask = (double)Width / Height;
        var map = (double)mapWidth / mapHeight;
        return Math.Abs((mask / map) - 1) <= AspectTolerance;
    }

    /// <summary>Decodes <paramref name="png"/>; a 400 on the field <c>fog</c> for anything that is not a valid mask.</summary>
    public static FogMask Decode(byte[] png)
    {
        if (!TryDecode(png, out var mask, out var error))
        {
            throw AppException.Validation("fog", error);
        }

        return mask;
    }

    private static bool TryDecode(byte[] png, out FogMask mask, out string error)
    {
        mask = null!;
        error = FormatMessage;
        var data = png.AsSpan();
        if (!data.StartsWith(Signature))
        {
            return false;
        }

        var offset = Signature.Length;
        int width = 0, height = 0;
        var sawHeader = false;
        var compressed = new MemoryStream();
        var ended = false;
        while (offset + 12 <= data.Length)
        {
            var length = BinaryPrimitives.ReadUInt32BigEndian(data[offset..]);
            if (length > int.MaxValue || offset + 12L + length > data.Length)
            {
                return false;
            }

            var type = data.Slice(offset + 4, 4);
            var body = data.Slice(offset + 8, (int)length);
            offset += 12 + (int)length;

            if (!sawHeader)
            {
                // IHDR must come first: width, height, depth, color type, compression, filter, interlace.
                if (!type.SequenceEqual("IHDR"u8) || body.Length != 13)
                {
                    return false;
                }

                width = BinaryPrimitives.ReadInt32BigEndian(body);
                height = BinaryPrimitives.ReadInt32BigEndian(body[4..]);
                var (depth, colorType, compression, filter, interlace) = (body[8], body[9], body[10], body[11], body[12]);
                if (colorType != 0 || depth != 8 || compression != 0 || filter != 0 || interlace != 0)
                {
                    return false;
                }

                if (width is < 1 or > MapFog.MaxSide || height is < 1 or > MapFog.MaxSide)
                {
                    error = $"La máscara de niebla debe medir entre 1 y {MapFog.MaxSide} píxeles por lado.";
                    return false;
                }

                sawHeader = true;
            }
            else if (type.SequenceEqual("IDAT"u8))
            {
                compressed.Write(body);
            }
            else if (type.SequenceEqual("IEND"u8))
            {
                ended = true;
                break;
            }
        }

        if (!sawHeader || !ended || compressed.Length == 0)
        {
            return false;
        }

        // Each row: one filter byte followed by one byte per pixel.
        var stride = width + 1;
        var raw = new byte[(long)stride * height];
        compressed.Position = 0;
        try
        {
            using var inflater = new ZLibStream(compressed, CompressionMode.Decompress);
            inflater.ReadExactly(raw);
        }
        catch (Exception e) when (e is InvalidDataException or EndOfStreamException)
        {
            return false;
        }

        var pixels = new byte[(long)width * height];
        for (var row = 0; row < height; row++)
        {
            var filterType = raw[row * stride];
            var line = raw.AsSpan((row * stride) + 1, width);
            var current = pixels.AsSpan(row * width, width);
            var previous = row == 0 ? Span<byte>.Empty : pixels.AsSpan((row - 1) * width, width);
            if (!Unfilter(filterType, line, previous, current))
            {
                return false;
            }
        }

        mask = new FogMask(width, height, pixels);
        return true;
    }

    /// <summary>Undoes one row filter (1 byte per pixel, so the "left" pixel is the previous byte).</summary>
    private static bool Unfilter(byte filterType, ReadOnlySpan<byte> line, ReadOnlySpan<byte> previous, Span<byte> current)
    {
        for (var i = 0; i < line.Length; i++)
        {
            int left = i > 0 ? current[i - 1] : 0;
            int up = previous.IsEmpty ? 0 : previous[i];
            int upLeft = i > 0 && !previous.IsEmpty ? previous[i - 1] : 0;
            int predictor;
            switch (filterType)
            {
                case 0:
                    predictor = 0;
                    break;
                case 1:
                    predictor = left;
                    break;
                case 2:
                    predictor = up;
                    break;
                case 3:
                    predictor = (left + up) / 2;
                    break;
                case 4:
                    predictor = Paeth(left, up, upLeft);
                    break;
                default:
                    return false;
            }

            current[i] = (byte)(line[i] + predictor);
        }

        return true;
    }

    private static int Paeth(int a, int b, int c)
    {
        var p = a + b - c;
        var pa = Math.Abs(p - a);
        var pb = Math.Abs(p - b);
        var pc = Math.Abs(p - c);
        return pa <= pb && pa <= pc ? a : pb <= pc ? b : c;
    }
}

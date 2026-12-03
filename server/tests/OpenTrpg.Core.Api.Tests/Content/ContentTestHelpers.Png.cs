using System.Net.Http.Headers;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Files;
using OpenTrpg.Core.Application.Lore;
using OpenTrpg.Core.Application.Maps;

namespace OpenTrpg.Core.Api.Tests.Content;

internal static partial class ContentTestHelpers
{
    public static byte[] RealPng(int width, int height, Func<int, int, byte> gray, byte colorType = 0, bool cycleFilters = true, byte interlace = 0)
    {
        var channels = colorType == 6 ? 4 : 1;
        var stride = width * channels;
        var rows = new byte[height][];
        for (var y = 0; y < height; y++)
        {
            rows[y] = new byte[stride];
            for (var x = 0; x < width; x++)
            {
                var v = gray(x, y);
                for (var c = 0; c < channels; c++)
                {
                    rows[y][(x * channels) + c] = colorType == 6 && c == 3 ? (byte)255 : v;
                }
            }
        }

        using var raw = new MemoryStream();
        for (var y = 0; y < height; y++)
        {
            var filter = cycleFilters ? (byte)(y % 5) : (byte)0;
            raw.WriteByte(filter);
            var prev = y > 0 ? rows[y - 1] : new byte[stride];
            for (var i = 0; i < stride; i++)
            {
                int left = i >= channels ? rows[y][i - channels] : 0;
                int up = prev[i];
                int upLeft = i >= channels ? prev[i - channels] : 0;
                var predictor = filter switch
                {
                    1 => left,
                    2 => up,
                    3 => (left + up) / 2,
                    4 => Paeth(left, up, upLeft),
                    _ => 0,
                };
                raw.WriteByte((byte)(rows[y][i] - predictor));
            }
        }

        using var compressed = new MemoryStream();
        using (var zlib = new System.IO.Compression.ZLibStream(compressed, System.IO.Compression.CompressionLevel.Optimal, leaveOpen: true))
        {
            zlib.Write(raw.ToArray());
        }

        using var png = new MemoryStream();
        png.Write([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
        var header = new byte[13];
        BigEndian(width).CopyTo(header, 0);
        BigEndian(height).CopyTo(header, 4);
        header[8] = 8;
        header[9] = colorType;
        header[12] = interlace;
        WriteChunk(png, "IHDR", header);
        WriteChunk(png, "IDAT", compressed.ToArray());
        WriteChunk(png, "IEND", []);
        return png.ToArray();
    }

    public static byte[] FogPng(int width, int height, Func<int, int, bool>? covered = null) =>
        RealPng(width, height, (x, y) => covered is null || covered(x, y) ? (byte)255 : (byte)0);

    private static int Paeth(int a, int b, int c)
    {
        var p = a + b - c;
        var (pa, pb, pc) = (Math.Abs(p - a), Math.Abs(p - b), Math.Abs(p - c));
        return pa <= pb && pa <= pc ? a : pb <= pc ? b : c;
    }

    private static void WriteChunk(Stream stream, string type, byte[] data)
    {
        var typeBytes = System.Text.Encoding.ASCII.GetBytes(type);
        stream.Write(BigEndian(data.Length));
        stream.Write(typeBytes);
        stream.Write(data);
        stream.Write(BigEndian((int)Crc32([.. typeBytes, .. data])));
    }

    private static uint Crc32(byte[] bytes)
    {
        var crc = 0xFFFFFFFFu;
        foreach (var b in bytes)
        {
            crc ^= b;
            for (var k = 0; k < 8; k++)
            {
                crc = (crc & 1) != 0 ? (crc >> 1) ^ 0xEDB88320u : crc >> 1;
            }
        }

        return ~crc;
    }

    private static byte[] BigEndian(int value) => [(byte)(value >> 24), (byte)(value >> 16), (byte)(value >> 8), (byte)value];
}

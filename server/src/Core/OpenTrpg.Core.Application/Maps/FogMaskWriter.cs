using System.Buffers.Binary;
using System.IO.Compression;
using System.Text;

namespace OpenTrpg.Core.Application.Maps;

public static class FogMaskWriter
{
    public const int NewMaskSide = 1024;

    public const byte Covered = 255;

    private static readonly uint[] CrcTable = BuildCrcTable();

    public static (int Width, int Height) SizeFor(int mapWidth, int mapHeight) =>
        mapWidth >= mapHeight
            ? (NewMaskSide, Math.Max(1, (int)Math.Round((double)NewMaskSide * mapHeight / mapWidth)))
            : (Math.Max(1, (int)Math.Round((double)NewMaskSide * mapWidth / mapHeight)), NewMaskSide);

    public static byte[] Filled(int width, int height, byte coverage)
    {
        var raw = new byte[(long)(width + 1) * height];
        for (var row = 0; row < height; row++)
        {
            Array.Fill(raw, coverage, (row * (width + 1)) + 1, width);
        }

        using var compressed = new MemoryStream();
        using (var zlib = new ZLibStream(compressed, CompressionLevel.Optimal, leaveOpen: true))
        {
            zlib.Write(raw);
        }

        var header = new byte[13];
        BinaryPrimitives.WriteInt32BigEndian(header, width);
        BinaryPrimitives.WriteInt32BigEndian(header.AsSpan(4), height);
        header[8] = 8;

        using var png = new MemoryStream();
        png.Write([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
        WriteChunk(png, "IHDR", header);
        WriteChunk(png, "IDAT", compressed.ToArray());
        WriteChunk(png, "IEND", []);
        return png.ToArray();
    }

    private static void WriteChunk(Stream stream, string type, byte[] data)
    {
        var typed = new byte[4 + data.Length];
        Encoding.ASCII.GetBytes(type).CopyTo(typed, 0);
        data.CopyTo(typed, 4);
        var buffer = new byte[4];
        BinaryPrimitives.WriteInt32BigEndian(buffer, data.Length);
        stream.Write(buffer);
        stream.Write(typed);
        BinaryPrimitives.WriteUInt32BigEndian(buffer, Crc(typed));
        stream.Write(buffer);
    }

    private static uint Crc(byte[] bytes)
    {
        var crc = 0xFFFFFFFFu;
        foreach (var b in bytes)
        {
            crc = CrcTable[(crc ^ b) & 0xFF] ^ (crc >> 8);
        }

        return ~crc;
    }

    private static uint[] BuildCrcTable()
    {
        var table = new uint[256];
        for (var n = 0u; n < 256; n++)
        {
            var c = n;
            for (var k = 0; k < 8; k++)
            {
                c = (c & 1) != 0 ? 0xEDB88320u ^ (c >> 1) : c >> 1;
            }

            table[n] = c;
        }

        return table;
    }
}

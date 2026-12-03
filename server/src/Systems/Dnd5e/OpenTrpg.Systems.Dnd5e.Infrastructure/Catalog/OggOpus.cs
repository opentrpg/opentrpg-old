using System.Buffers.Binary;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal enum OggOpusProblem
{
    None,
    NotOgg,
    NotOpus,
}

internal readonly record struct OggOpusInfo(OggOpusProblem Problem, int DurationMs);

internal static class OggOpus
{
    public const int SampleRate = 48_000;

    private const int PageHeaderLength = 27;

    private static ReadOnlySpan<byte> Capture => "OggS"u8;

    private static ReadOnlySpan<byte> OpusHead => "OpusHead"u8;

    public static OggOpusInfo Read(ReadOnlySpan<byte> data)
    {
        if (data.Length < PageHeaderLength || !data[..4].SequenceEqual(Capture))
        {
            return new(OggOpusProblem.NotOgg, 0);
        }

        var offset = 0;
        var preSkip = -1;
        long granule = 0;
        while (offset < data.Length)
        {
            if (data.Length - offset < PageHeaderLength || !data.Slice(offset, 4).SequenceEqual(Capture))
            {
                return new(OggOpusProblem.NotOgg, 0);
            }

            var segments = data[offset + 26];
            var tableEnd = offset + PageHeaderLength + segments;
            if (tableEnd > data.Length)
            {
                return new(OggOpusProblem.NotOgg, 0);
            }

            var bodyLength = 0;
            foreach (var lacing in data[(offset + PageHeaderLength)..tableEnd])
            {
                bodyLength += lacing;
            }

            if (tableEnd + bodyLength > data.Length)
            {
                return new(OggOpusProblem.NotOgg, 0);
            }

            if (offset == 0)
            {
                var body = data.Slice(tableEnd, bodyLength);
                if (body.Length < 19 || !body[..8].SequenceEqual(OpusHead))
                {
                    return new(OggOpusProblem.NotOpus, 0);
                }

                preSkip = BinaryPrimitives.ReadUInt16LittleEndian(body[10..12]);
            }

            var pageGranule = BinaryPrimitives.ReadInt64LittleEndian(data.Slice(offset + 6, 8));
            if (pageGranule >= 0)
            {
                granule = pageGranule;
            }

            offset = tableEnd + bodyLength;
        }

        var samples = granule - preSkip;
        return samples < 0 ? new(OggOpusProblem.NotOpus, 0) : new(OggOpusProblem.None, (int)Math.Min(int.MaxValue, samples * 1000 / SampleRate));
    }
}

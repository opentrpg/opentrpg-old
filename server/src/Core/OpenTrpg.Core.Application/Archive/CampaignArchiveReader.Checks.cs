using OpenTrpg.Core.Application.Resources;
using System.IO.Compression;
using System.Security.Cryptography;
using System.Text.Json;
using System.Text.Json.Nodes;

namespace OpenTrpg.Core.Application.Archive;

public sealed partial class CampaignArchiveReader
{
    private void CheckEntries()
    {
        IReadOnlyCollection<ZipArchiveEntry> entries;
        try
        {
            entries = _zip.Entries;
        }
        catch (InvalidDataException)
        {
            throw CampaignArchiveErrors.Invalid(Strings.ArchiveNotZip);
        }

        if (entries.Count > CampaignArchiveFormat.MaxEntries)
        {
            throw CampaignArchiveErrors.Invalid(string.Format(Strings.ArchiveTooManyEntries, CampaignArchiveFormat.MaxEntries));
        }

        foreach (var entry in entries)
        {
            var name = entry.FullName;
            if (CampaignArchiveFormat.IsFolderEntry(name) && entry.Length == 0)
            {
                continue;
            }

            if (!CampaignArchiveFormat.IsAllowedEntryName(name))
            {
                throw CampaignArchiveErrors.Invalid(string.Format(Strings.ArchiveEntryNotAllowed, Printable(name)));
            }

            if (((entry.ExternalAttributes >> 16) & UnixFileTypeMask) == UnixSymlink)
            {
                throw CampaignArchiveErrors.Invalid(string.Format(Strings.ArchiveContainsLink, Printable(name)));
            }

            if (!_entries.TryAdd(name, entry))
            {
                throw CampaignArchiveErrors.Invalid(string.Format(Strings.ArchiveEntryRepeated, Printable(name)));
            }

            var limit = LimitOf(name);
            if (entry.Length < 0 || entry.Length > limit)
            {
                throw CampaignArchiveErrors.Invalid(string.Format(Strings.ArchiveEntryTooLarge, Printable(name)));
            }

            DeclaredUncompressedBytes += entry.Length;
            if (DeclaredUncompressedBytes > _limits.MaxUncompressedBytes)
            {
                throw CampaignArchiveErrors.Invalid(Strings.ArchiveTooLargeDecompressed);
            }
        }

        if (!_entries.ContainsKey(CampaignArchiveFormat.ManifestEntry) || !_entries.ContainsKey(CampaignArchiveFormat.CampaignEntry))
        {
            throw CampaignArchiveErrors.Invalid(Strings.ArchiveManifestMissing);
        }
    }

    private long LimitOf(string name) =>
        name.StartsWith(CampaignArchiveFormat.FilesFolder, StringComparison.Ordinal) ? _limits.MaxFileBytes : _limits.MaxJsonBytes;

    private void CopyLimited(ZipArchiveEntry entry, Stream destination, long limit)
    {
        var allowed = Math.Min(Math.Min(entry.Length, limit), _limits.MaxUncompressedBytes - _uncompressed);
        var buffer = new byte[81_920];
        long total = 0;
        try
        {
            using var source = entry.Open();
            int read;
            while ((read = source.Read(buffer, 0, buffer.Length)) > 0)
            {
                total += read;
                if (total > allowed)
                {
                    throw CampaignArchiveErrors.Invalid(string.Format(Strings.ArchiveEntryExceedsLimit, Printable(entry.FullName)));
                }

                destination.Write(buffer, 0, read);
            }
        }
        catch (InvalidDataException)
        {
            throw CampaignArchiveErrors.Invalid(string.Format(Strings.ArchiveEntryDamaged, Printable(entry.FullName)));
        }

        _uncompressed += total;
    }

    private static string Printable(string name)
    {
        var clean = new string(name.Where(c => !char.IsControl(c)).Take(80).ToArray());
        return name.Length > 80 ? clean + "…" : clean;
    }


    private sealed class HashingStream(Stream inner) : Stream
    {
        private readonly IncrementalHash _hash = IncrementalHash.CreateHash(HashAlgorithmName.SHA256);

        public override bool CanRead => false;

        public override bool CanSeek => false;

        public override bool CanWrite => true;

        public override long Length => throw new NotSupportedException();

        public override long Position { get => throw new NotSupportedException(); set => throw new NotSupportedException(); }

        public string HashHex() => Convert.ToHexStringLower(_hash.GetHashAndReset());

        public override void Write(byte[] buffer, int offset, int count)
        {
            _hash.AppendData(buffer, offset, count);
            inner.Write(buffer, offset, count);
        }

        public override void Flush() => inner.Flush();

        public override int Read(byte[] buffer, int offset, int count) => throw new NotSupportedException();

        public override long Seek(long offset, SeekOrigin origin) => throw new NotSupportedException();

        public override void SetLength(long value) => throw new NotSupportedException();

        protected override void Dispose(bool disposing)
        {
            if (disposing)
            {
                _hash.Dispose();
            }

            base.Dispose(disposing);
        }
    }
}

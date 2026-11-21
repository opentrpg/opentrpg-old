using System.IO.Compression;
using System.Security.Cryptography;
using System.Text.Json;
using System.Text.Json.Nodes;

namespace OpenTrpg.Core.Application.Archive;

/// <summary>
/// Reads a campaign archive as hostile input. On opening it checks the number of entries, that every name is one the
/// format expects (no folders, <c>..</c>, absolute paths or links) and the declared sizes; while reading it never
/// trusts them: every entry is decompressed counting bytes, against its own limit and the total, so a compression bomb
/// stops at the limit. The JSON entries are parsed with a depth limit and the files are checked against the SHA-256 of
/// their name while they are copied to a temporary folder (removed on dispose).
/// </summary>
public sealed class CampaignArchiveReader : IDisposable
{
    private const int UnixFileTypeMask = 0xF000;
    private const int UnixSymlink = 0xA000;

    private readonly ZipArchive _zip;
    private readonly ICampaignArchiveLimits _limits;
    private readonly Dictionary<string, ZipArchiveEntry> _entries = new(StringComparer.Ordinal);
    private readonly Dictionary<string, string> _extracted = new(StringComparer.Ordinal);
    private readonly string _tempFolder = Path.Combine(Path.GetTempPath(), $"opentrpg-import-{Guid.NewGuid():N}");
    private long _uncompressed;

    private CampaignArchiveReader(ZipArchive zip, ICampaignArchiveLimits limits)
    {
        _zip = zip;
        _limits = limits;
    }

    /// <summary>Sum of the sizes the entries declare once uncompressed.</summary>
    public long DeclaredUncompressedBytes { get; private set; }

    /// <summary>The hashes of the <c>files/</c> entries.</summary>
    public IEnumerable<string> FileHashes => _entries.Keys
        .Where(k => k.StartsWith(CampaignArchiveFormat.FilesFolder, StringComparison.Ordinal))
        .Select(k => k[CampaignArchiveFormat.FilesFolder.Length..]);

    /// <summary>Opens and checks the archive (a seekable stream, left open). Throws <see cref="CampaignArchiveErrors.Invalid"/>.</summary>
    public static CampaignArchiveReader Open(Stream stream, ICampaignArchiveLimits limits)
    {
        ZipArchive zip;
        try
        {
            zip = new ZipArchive(stream, ZipArchiveMode.Read, leaveOpen: true);
        }
        catch (Exception exception) when (exception is InvalidDataException or ArgumentException or IOException)
        {
            throw CampaignArchiveErrors.Invalid("El archivo no es un archivo de campaña de OpenTRPG (ZIP no válido).");
        }

        var reader = new CampaignArchiveReader(zip, limits);
        try
        {
            reader.CheckEntries();
            return reader;
        }
        catch
        {
            reader.Dispose();
            throw;
        }
    }

    public bool Has(string entryName) => _entries.ContainsKey(entryName);

    /// <summary>A JSON entry, which must be an object; null when it is missing and not <paramref name="required"/>.</summary>
    public JsonObject? ReadJson(string entryName, bool required)
    {
        if (!_entries.TryGetValue(entryName, out var entry))
        {
            return required ? throw CampaignArchiveErrors.Invalid($"Falta «{entryName}» en el archivo.") : null;
        }

        using var buffer = new MemoryStream();
        CopyLimited(entry, buffer, _limits.MaxJsonBytes);
        try
        {
            var node = JsonNode.Parse(
                buffer.GetBuffer().AsSpan(0, (int)buffer.Length),
                documentOptions: new JsonDocumentOptions { MaxDepth = CampaignArchiveFormat.MaxJsonDepth });
            return node as JsonObject ?? throw CampaignArchiveErrors.Invalid($"«{entryName}» no es un objeto JSON.");
        }
        catch (JsonException)
        {
            throw CampaignArchiveErrors.Invalid($"«{entryName}» no es un JSON válido.");
        }
    }

    /// <summary>
    /// Copies <c>files/&lt;sha256&gt;</c> to the temporary folder, checking its hash, and returns its path (once per hash).
    /// A missing entry or a hash that does not match is an invalid archive.
    /// </summary>
    public string Extract(string sha256)
    {
        if (_extracted.TryGetValue(sha256, out var done))
        {
            return done;
        }

        var name = CampaignArchiveFormat.FileEntry(sha256);
        if (!CampaignArchiveFormat.IsSha256(sha256) || !_entries.TryGetValue(name, out var entry))
        {
            throw CampaignArchiveErrors.Invalid("Falta en el archivo uno de los ficheros que usa la campaña.");
        }

        Directory.CreateDirectory(_tempFolder);
        var path = Path.Combine(_tempFolder, sha256);
        using (var output = new FileStream(path, FileMode.CreateNew, FileAccess.Write, FileShare.None))
        using (var hasher = new HashingStream(output))
        {
            CopyLimited(entry, hasher, _limits.MaxFileBytes);
            if (!string.Equals(hasher.HashHex(), sha256, StringComparison.Ordinal))
            {
                throw CampaignArchiveErrors.Invalid("Un fichero del archivo no coincide con su hash: el archivo está dañado o se ha modificado.");
            }
        }

        _extracted[sha256] = path;
        return path;
    }

    public void Dispose()
    {
        _zip.Dispose();
        try
        {
            if (Directory.Exists(_tempFolder))
            {
                Directory.Delete(_tempFolder, recursive: true);
            }
        }
        catch (Exception exception) when (exception is IOException or UnauthorizedAccessException)
        {
            // A leftover temporary folder is harmless; the system cleans its temporary directory.
        }
    }

    private void CheckEntries()
    {
        IReadOnlyCollection<ZipArchiveEntry> entries;
        try
        {
            entries = _zip.Entries;
        }
        catch (InvalidDataException)
        {
            throw CampaignArchiveErrors.Invalid("El archivo no es un archivo de campaña de OpenTRPG (ZIP no válido).");
        }

        if (entries.Count > CampaignArchiveFormat.MaxEntries)
        {
            throw CampaignArchiveErrors.Invalid($"El archivo tiene demasiadas entradas (máximo {CampaignArchiveFormat.MaxEntries}).");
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
                throw CampaignArchiveErrors.Invalid($"El archivo contiene una entrada no permitida: «{Printable(name)}».");
            }

            if (((entry.ExternalAttributes >> 16) & UnixFileTypeMask) == UnixSymlink)
            {
                throw CampaignArchiveErrors.Invalid($"El archivo contiene un enlace: «{Printable(name)}».");
            }

            if (!_entries.TryAdd(name, entry))
            {
                throw CampaignArchiveErrors.Invalid($"El archivo repite la entrada «{Printable(name)}».");
            }

            var limit = LimitOf(name);
            if (entry.Length < 0 || entry.Length > limit)
            {
                throw CampaignArchiveErrors.Invalid($"La entrada «{Printable(name)}» es demasiado grande una vez descomprimida.");
            }

            DeclaredUncompressedBytes += entry.Length;
            if (DeclaredUncompressedBytes > _limits.MaxUncompressedBytes)
            {
                throw CampaignArchiveErrors.Invalid("El archivo descomprimido supera el tamaño máximo permitido.");
            }
        }

        if (!_entries.ContainsKey(CampaignArchiveFormat.ManifestEntry) || !_entries.ContainsKey(CampaignArchiveFormat.CampaignEntry))
        {
            throw CampaignArchiveErrors.Invalid("El archivo no es un archivo de campaña de OpenTRPG (faltan manifest.json o campaign.json).");
        }
    }

    private long LimitOf(string name) =>
        name.StartsWith(CampaignArchiveFormat.FilesFolder, StringComparison.Ordinal) ? _limits.MaxFileBytes : _limits.MaxJsonBytes;

    /// <summary>
    /// Decompresses an entry counting the bytes: never more than the size it declares, its own limit or what remains of
    /// the total. Whatever passes them is a compression bomb or a damaged archive.
    /// </summary>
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
                    throw CampaignArchiveErrors.Invalid($"La entrada «{Printable(entry.FullName)}» se descomprime más allá del límite permitido.");
                }

                destination.Write(buffer, 0, read);
            }
        }
        catch (InvalidDataException)
        {
            throw CampaignArchiveErrors.Invalid($"La entrada «{Printable(entry.FullName)}» está dañada.");
        }

        _uncompressed += total;
    }

    /// <summary>The name without control characters and at most 80 characters, to quote it in a message.</summary>
    private static string Printable(string name)
    {
        var clean = new string(name.Where(c => !char.IsControl(c)).Take(80).ToArray());
        return name.Length > 80 ? clean + "…" : clean;
    }

    /// <summary>Writes through to another stream while computing the SHA-256 of what passes.</summary>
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

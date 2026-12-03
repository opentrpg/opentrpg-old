using OpenTrpg.Core.Application.Resources;
using System.IO.Compression;
using System.Security.Cryptography;
using System.Text.Json;
using System.Text.Json.Nodes;

namespace OpenTrpg.Core.Application.Archive;

public sealed partial class CampaignArchiveReader : IDisposable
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

    public long DeclaredUncompressedBytes { get; private set; }

    public IEnumerable<string> FileHashes => _entries.Keys
        .Where(k => k.StartsWith(CampaignArchiveFormat.FilesFolder, StringComparison.Ordinal))
        .Select(k => k[CampaignArchiveFormat.FilesFolder.Length..]);

    public static CampaignArchiveReader Open(Stream stream, ICampaignArchiveLimits limits)
    {
        ZipArchive zip;
        try
        {
            zip = new ZipArchive(stream, ZipArchiveMode.Read, leaveOpen: true);
        }
        catch (Exception exception) when (exception is InvalidDataException or ArgumentException or IOException)
        {
            throw CampaignArchiveErrors.Invalid(Strings.ArchiveNotZip);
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

    public JsonObject? ReadJson(string entryName, bool required)
    {
        if (!_entries.TryGetValue(entryName, out var entry))
        {
            return required ? throw CampaignArchiveErrors.Invalid(string.Format(Strings.ArchiveEntryMissing, entryName)) : null;
        }

        using var buffer = new MemoryStream();
        CopyLimited(entry, buffer, _limits.MaxJsonBytes);
        try
        {
            var node = JsonNode.Parse(
                buffer.GetBuffer().AsSpan(0, (int)buffer.Length),
                documentOptions: new JsonDocumentOptions { MaxDepth = CampaignArchiveFormat.MaxJsonDepth });
            return node as JsonObject ?? throw CampaignArchiveErrors.Invalid(string.Format(Strings.ArchiveEntryNotJsonObject, entryName));
        }
        catch (JsonException)
        {
            throw CampaignArchiveErrors.Invalid(string.Format(Strings.ArchiveEntryInvalidJson, entryName));
        }
    }

    public string Extract(string sha256)
    {
        if (_extracted.TryGetValue(sha256, out var done))
        {
            return done;
        }

        var name = CampaignArchiveFormat.FileEntry(sha256);
        if (!CampaignArchiveFormat.IsSha256(sha256) || !_entries.TryGetValue(name, out var entry))
        {
            throw CampaignArchiveErrors.Invalid(Strings.ArchiveFileMissing);
        }

        Directory.CreateDirectory(_tempFolder);
        var path = Path.Combine(_tempFolder, sha256);
        using (var output = new FileStream(path, FileMode.CreateNew, FileAccess.Write, FileShare.None))
        using (var hasher = new HashingStream(output))
        {
            CopyLimited(entry, hasher, _limits.MaxFileBytes);
            if (!string.Equals(hasher.HashHex(), sha256, StringComparison.Ordinal))
            {
                throw CampaignArchiveErrors.Invalid(Strings.ArchiveFileHashMismatch);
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
        }
    }
}

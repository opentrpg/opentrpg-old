using System.IO.Compression;
using System.Security.Cryptography;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Resources;

namespace OpenTrpg.Core.Application.Archive;

public sealed partial class ExportCampaignHandler
{
    private static async Task WriteJsonAsync(ZipArchive zip, string name, JsonObject json, CancellationToken cancellationToken)
    {
        var entry = zip.CreateEntry(name, CompressionLevel.Optimal);
        await using var stream = entry.Open();
        await JsonSerializer.SerializeAsync(stream, json, Json, cancellationToken);
    }

    private static async Task WriteBlobAsync(ZipArchive zip, string sha256, Func<Stream?> open, CancellationToken cancellationToken)
    {
        await using var source = open()
            ?? throw AppException.Conflict(Strings.ArchiveExportFileMissing, "missing-file");
        var entry = zip.CreateEntry(CampaignArchiveFormat.FileEntry(sha256), CompressionLevel.Fastest);
        using var hash = IncrementalHash.CreateHash(HashAlgorithmName.SHA256);
        await using (var target = entry.Open())
        {
            var buffer = new byte[81_920];
            int read;
            while ((read = await source.ReadAsync(buffer, cancellationToken)) > 0)
            {
                hash.AppendData(buffer, 0, read);
                await target.WriteAsync(buffer.AsMemory(0, read), cancellationToken);
            }
        }

        if (!string.Equals(Convert.ToHexStringLower(hash.GetHashAndReset()), sha256, StringComparison.Ordinal))
        {
            throw AppException.Conflict(Strings.ArchiveExportFileChanged, "missing-file");
        }
    }

    internal static string FileNameOf(string name)
    {
        var chars = name.Normalize(System.Text.NormalizationForm.FormD)
            .Where(c => System.Globalization.CharUnicodeInfo.GetUnicodeCategory(c) != System.Globalization.UnicodeCategory.NonSpacingMark)
            .Select(c => char.IsAsciiLetterOrDigit(c) ? char.ToLowerInvariant(c) : '-')
            .ToArray();
        var slug = string.Join('-', new string(chars).Split('-', StringSplitOptions.RemoveEmptyEntries));
        if (slug.Length > 60)
        {
            slug = slug[..60].TrimEnd('-');
        }

        return slug.Length == 0 ? Strings.ArchiveDefaultFileName : slug;
    }

    private static void TryDelete(string path)
    {
        try
        {
            File.Delete(path);
        }
        catch (Exception exception) when (exception is IOException or UnauthorizedAccessException)
        {
        }
    }
}

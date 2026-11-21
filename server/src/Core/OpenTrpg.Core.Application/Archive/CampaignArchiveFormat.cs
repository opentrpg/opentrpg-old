using System.Text.RegularExpressions;
using OpenTrpg.Core.Application.Common;

namespace OpenTrpg.Core.Application.Archive;

/// <summary>
/// The campaign archive (<c>.otrpg</c>, phase 39B): a ZIP with <c>manifest.json</c>, <c>campaign.json</c> (the core data),
/// <c>system/&lt;systemId&gt;.json</c> (what the game system adds, <see cref="ICampaignArchiveContributor"/>) and
/// <c>files/&lt;sha256&gt;</c> (the bytes of the images, attachments, documents and fog masks, once per hash).
/// See <c>docs/export-import.md</c> and ADR 0012.
/// </summary>
public static partial class CampaignArchiveFormat
{
    public const string Format = "opentrpg-campaign";
    public const int Version = 1;
    public const string FileExtension = ".otrpg";

    public const string ManifestEntry = "manifest.json";
    public const string CampaignEntry = "campaign.json";
    public const string SystemFolder = "system/";
    public const string FilesFolder = "files/";

    /// <summary>Most entries an archive may have.</summary>
    public const int MaxEntries = 20_000;

    /// <summary>Nesting allowed in the JSON entries (the format needs about 6 levels).</summary>
    public const int MaxJsonDepth = 32;

    public static string SystemEntry(string systemId) => $"{SystemFolder}{systemId}.json";

    public static string FileEntry(string sha256) => FilesFolder + sha256;

    /// <summary>The only entry names an archive may contain: no directories, <c>..</c>, absolute paths or other files.</summary>
    public static bool IsAllowedEntryName(string name) => AllowedEntry().IsMatch(name);

    /// <summary>Folder entries some ZIP tools add; they carry nothing and are skipped.</summary>
    public static bool IsFolderEntry(string name) => name is SystemFolder or FilesFolder;

    public static bool IsSha256(string? value) => value is not null && Sha256().IsMatch(value);

    [GeneratedRegex("^(manifest\\.json|campaign\\.json|system/[a-z0-9-]{1,32}\\.json|files/[0-9a-f]{64})$", RegexOptions.CultureInvariant)]
    private static partial Regex AllowedEntry();

    [GeneratedRegex("^[0-9a-f]{64}$", RegexOptions.CultureInvariant)]
    private static partial Regex Sha256();
}

/// <summary>Limits of the campaign import (<c>Import:*</c> in the configuration).</summary>
public interface ICampaignArchiveLimits
{
    /// <summary>Largest archive accepted (<c>Import:MaxCampaignArchiveMb</c>, 512 MB by default).</summary>
    long MaxArchiveBytes { get; }

    /// <summary>Largest total of the uncompressed entries (<c>Import:MaxCampaignArchiveUncompressedMb</c>, 2048 MB by default).</summary>
    long MaxUncompressedBytes { get; }

    /// <summary>Largest JSON entry once uncompressed (<c>Import:MaxCampaignArchiveJsonMb</c>, 64 MB by default).</summary>
    long MaxJsonBytes { get; }

    /// <summary>Largest file entry once uncompressed: the maximum upload size of the instance.</summary>
    long MaxFileBytes { get; }
}

/// <summary>The 400 answers of an archive that cannot be imported.</summary>
public static class CampaignArchiveErrors
{
    public const string InvalidCode = "invalid-archive";

    public static AppException Invalid(string message) => AppException.Validation("file", message, InvalidCode);

    public static AppException UnknownSystem(string systemId) =>
        AppException.Validation("systemId", $"Este servidor no tiene el sistema «{systemId}».", "unknown-system");
}

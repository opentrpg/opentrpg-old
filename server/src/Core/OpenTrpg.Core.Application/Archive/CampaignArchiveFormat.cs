using OpenTrpg.Core.Application.Resources;
using System.Text.RegularExpressions;
using OpenTrpg.Core.Application.Common;

namespace OpenTrpg.Core.Application.Archive;

public static partial class CampaignArchiveFormat
{
    public const string Format = "opentrpg-campaign";
    public const int Version = 2;
    public const string FileExtension = ".otrpg";

    public const string ManifestEntry = "manifest.json";
    public const string CampaignEntry = "campaign.json";
    public const string SystemFolder = "system/";
    public const string FilesFolder = "files/";

    public const int MaxEntries = 20_000;

    public const int MaxJsonDepth = 32;

    public static string SystemEntry(string systemId) => $"{SystemFolder}{systemId}.json";

    public static string FileEntry(string sha256) => FilesFolder + sha256;

    public static bool IsAllowedEntryName(string name) => AllowedEntry().IsMatch(name);

    public static bool IsFolderEntry(string name) => name is SystemFolder or FilesFolder;

    public static bool IsSha256(string? value) => value is not null && Sha256().IsMatch(value);

    [GeneratedRegex("^(manifest\\.json|campaign\\.json|system/[a-z0-9-]{1,32}\\.json|files/[0-9a-f]{64})$", RegexOptions.CultureInvariant)]
    private static partial Regex AllowedEntry();

    [GeneratedRegex("^[0-9a-f]{64}$", RegexOptions.CultureInvariant)]
    private static partial Regex Sha256();
}

public interface ICampaignArchiveLimits
{
    long MaxArchiveBytes { get; }

    long MaxUncompressedBytes { get; }

    long MaxJsonBytes { get; }

    long MaxFileBytes { get; }
}

public static class CampaignArchiveErrors
{
    public const string InvalidCode = "invalid-archive";

    public static AppException Invalid(string message) => AppException.Validation("file", message, InvalidCode);

    public static AppException UnknownSystem(string systemId) =>
        AppException.Validation("systemId", string.Format(Strings.ArchiveUnknownSystem, systemId), "unknown-system");
}

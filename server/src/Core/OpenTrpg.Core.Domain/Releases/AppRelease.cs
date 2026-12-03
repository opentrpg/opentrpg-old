using System.Text.RegularExpressions;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Resources;

namespace OpenTrpg.Core.Domain.Releases;

public sealed partial class AppRelease : EntityBase
{
    public const int VersionMaxLength = 32;
    public const int NotesMaxLength = 4000;

    private AppRelease()
    {
    }

    public string Version { get; private set; } = string.Empty;

    public int BuildNumber { get; private set; }

    public Guid FileId { get; private set; }

    public string? Notes { get; private set; }

    public bool IsMandatory { get; private set; }

    public DateTimeOffset PublishedAt { get; private set; }

    public static bool IsValidVersion(string? version) =>
        version is not null && version.Length <= VersionMaxLength && SemanticVersionPattern().IsMatch(version);

    public static AppRelease Create(string version, int buildNumber, Guid fileId, string? notes, bool isMandatory, DateTimeOffset now)
    {
        var trimmedVersion = (version ?? string.Empty).Trim();
        if (!IsValidVersion(trimmedVersion))
        {
            throw DomainException.RuleViolation(Strings.ReleaseVersionFormat);
        }

        if (buildNumber < 1)
        {
            throw DomainException.RuleViolation(Strings.ReleaseBuildNumberInvalid);
        }

        var trimmedNotes = notes?.Trim();
        if (trimmedNotes is { Length: > NotesMaxLength })
        {
            throw DomainException.RuleViolation(string.Format(Strings.ReleaseNotesTooLong, NotesMaxLength));
        }

        return new AppRelease
        {
            Version = trimmedVersion,
            BuildNumber = buildNumber,
            FileId = fileId,
            Notes = string.IsNullOrEmpty(trimmedNotes) ? null : trimmedNotes,
            IsMandatory = isMandatory,
            PublishedAt = now,
            CreatedAt = now,
        };
    }

    [GeneratedRegex(@"^[0-9]+\.[0-9]+\.[0-9]+\z")]
    private static partial Regex SemanticVersionPattern();
}

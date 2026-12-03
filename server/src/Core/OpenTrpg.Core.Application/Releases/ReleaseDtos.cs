using OpenTrpg.Core.Domain.Files;
using OpenTrpg.Core.Domain.Releases;

namespace OpenTrpg.Core.Application.Releases;

public static class ReleaseUrls
{
    public static string DownloadFor(int buildNumber) => $"/api/v1/app/download/{buildNumber}";

    public static string FileNameFor(string version) => $"opentrpg-{version}.apk";
}

public sealed record LatestReleaseDto(
    string Version,
    int BuildNumber,
    string Notes,
    bool IsMandatory,
    string DownloadUrl,
    long SizeBytes,
    DateTimeOffset PublishedAt)
{
    public static LatestReleaseDto From(AppRelease release, StoredFile file) => new(
        release.Version,
        release.BuildNumber,
        release.Notes ?? string.Empty,
        release.IsMandatory,
        ReleaseUrls.DownloadFor(release.BuildNumber),
        file.SizeBytes,
        release.PublishedAt);
}

public sealed record ReleaseDto(
    Guid Id,
    string Version,
    int BuildNumber,
    string Notes,
    bool IsMandatory,
    string DownloadUrl,
    long SizeBytes,
    DateTimeOffset PublishedAt)
{
    public static ReleaseDto From(AppRelease release, StoredFile file) => new(
        release.Id,
        release.Version,
        release.BuildNumber,
        release.Notes ?? string.Empty,
        release.IsMandatory,
        ReleaseUrls.DownloadFor(release.BuildNumber),
        file.SizeBytes,
        release.PublishedAt);
}

public sealed record StatsUsersDto(int Total, int Active);

public sealed record StatsFilesDto(int Count, long TotalBytes);

public sealed record StatsLatestReleaseDto(string Version, int BuildNumber, DateTimeOffset PublishedAt);

public sealed record AdminStatsDto(
    string ApiVersion,
    StatsUsersDto Users,
    int Campaigns,
    int Characters,
    int ScheduledSessions,
    StatsFilesDto Files,
    StatsLatestReleaseDto? LatestRelease);

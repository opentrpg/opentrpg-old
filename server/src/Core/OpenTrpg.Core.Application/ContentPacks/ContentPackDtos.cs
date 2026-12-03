using OpenTrpg.Core.Application.Resources;

namespace OpenTrpg.Core.Application.ContentPacks;

public sealed record ContentPackDto(
    string Id,
    string SystemId,
    string Name,
    string Version,
    int FormatVersion,
    bool IsBase,
    DateTimeOffset ImportedAt,
    IReadOnlyDictionary<string, int> Counts)
{
    public IReadOnlyList<string> Requires { get; init; } = [];
}

public sealed record ContentPackImportResultDto(string Id, string Name, string Version, IReadOnlyDictionary<string, int> Counts)
{
    public string SystemId { get; init; } = string.Empty;

    public int FormatVersion { get; init; }

    public IReadOnlyList<string> Requires { get; init; } = [];
}

public sealed record CatalogSourceDto(string Id, string Name, string? Version)
{
    public bool IsBase { get; init; }

    public bool? Enabled { get; init; }
}

public sealed record CampaignContentPackDto(string Id, string Name, string Version, bool IsBase, bool Enabled, IReadOnlyList<string> Requires);

public sealed record SetCampaignContentPacksRequest(IReadOnlyList<string>? PackIds);

public static class ContentPackLimits
{
    public const long MaxFileBytes = 20L * 1024 * 1024;

    public const int MaxEnabledPerCampaign = 50;
}

public sealed class ContentPackInvalidException(IReadOnlyList<string> errors)
    : Exception(errors.Count == 1 ? errors[0] : string.Format(Strings.ContentPackInvalidMany, errors.Count))
{
    public IReadOnlyList<string> Errors { get; } = errors;
}

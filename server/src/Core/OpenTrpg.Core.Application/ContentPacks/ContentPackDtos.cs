using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Domain.Catalog;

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

    public string? Edition { get; init; }

    public DateOnly? ReleasedOn { get; init; }

    public string Language { get; init; } = LocalizedText.DefaultLanguage;

    public string Kind { get; init; } = nameof(ContentPackKind.Content);

    public IReadOnlyList<string> Translates { get; init; } = [];

    [System.Text.Json.Serialization.JsonIgnore]
    public string LocalizedJson { get; init; } = LocalizedText.Empty;
}

public sealed record ContentPackImportResultDto(string Id, string Name, string Version, IReadOnlyDictionary<string, int> Counts)
{
    public string SystemId { get; init; } = string.Empty;

    public int FormatVersion { get; init; }

    public IReadOnlyList<string> Requires { get; init; } = [];

    public string Kind { get; init; } = nameof(ContentPackKind.Content);

    public string Language { get; init; } = LocalizedText.DefaultLanguage;

    public IReadOnlyList<string> Translates { get; init; } = [];
}

public sealed record CatalogSourceDto(string Id, string Name, string? Version)
{
    public bool IsBase { get; init; }

    public bool? Enabled { get; init; }

    public string Language { get; init; } = LocalizedText.DefaultLanguage;

    public IReadOnlyDictionary<string, object?>? Original { get; init; }
}

public sealed record CampaignContentPackDto(string Id, string Name, string Version, bool IsBase, bool Enabled, IReadOnlyList<string> Requires)
{
    public string? Edition { get; init; }

    public DateOnly? ReleasedOn { get; init; }

    public string Kind { get; init; } = nameof(ContentPackKind.Content);

    public string Language { get; init; } = LocalizedText.DefaultLanguage;

    public IReadOnlyList<string> Translates { get; init; } = [];

    public static CampaignContentPackDto From(ContentPack pack, bool enabled, ContentTexts texts) =>
        new(pack.Id, texts.Name(pack.Id, pack.LocalizedJson, pack.Name), pack.Version, pack.IsBase, enabled, pack.Requires)
        {
            Edition = pack.Edition,
            ReleasedOn = pack.ReleasedOn,
            Kind = pack.Kind.ToString(),
            Language = pack.Language,
            Translates = TranslatesOf(pack),
        };

    public static IReadOnlyList<string> TranslatesOf(ContentPack pack) => pack.Kind == ContentPackKind.Translation ? pack.Requires : [];
}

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

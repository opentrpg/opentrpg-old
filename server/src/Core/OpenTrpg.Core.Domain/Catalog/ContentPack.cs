using OpenTrpg.Core.Domain.Campaigns;

namespace OpenTrpg.Core.Domain.Catalog;

public sealed class ContentPack
{
    public const int IdMaxLength = CatalogSources.MaxLength;
    public const int NameMaxLength = 200;
    public const int VersionMaxLength = 40;
    public const int EditionMaxLength = CatalogProvenance.EditionMaxLength;

    public required string Id { get; init; }

    public required string SystemId { get; init; }

    public required string Name { get; init; }

    public required string Version { get; init; }

    public int FormatVersion { get; init; }

    public string? Edition { get; init; }

    public string Language { get; init; } = LocalizedText.DefaultLanguage;

    public string LocalizedJson { get; init; } = LocalizedText.Empty;

    public DateOnly? ReleasedOn { get; init; }

    public bool IsBase { get; init; }

    public ContentPackKind Kind { get; init; } = ContentPackKind.Content;

    public DateTimeOffset ImportedAt { get; init; }

    public string CountsJson { get; init; } = "{}";

    public string ElementsJson { get; init; } = "{}";

    public IReadOnlyList<string> Requires { get; init; } = [];
}

public enum ContentPackKind
{
    Content,
    Translation,
}

public sealed class CampaignContentPack
{
    public required Guid CampaignId { get; init; }

    public required string PackId { get; init; }

    public DateTimeOffset EnabledAt { get; init; }

    public Guid EnabledByUserId { get; init; }
}

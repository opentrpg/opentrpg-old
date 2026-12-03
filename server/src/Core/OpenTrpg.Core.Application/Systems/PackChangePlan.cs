namespace OpenTrpg.Core.Application.Systems;

public static class PackContentChanges
{
    public const string Removed = "removed";

    public const string Changed = "changed";

    public const string Renamed = "renamed";
}

public sealed record PackElementRef(string Type, string Index, string Name);

public sealed record PackRenameRef(string Type, string From, string To);

public sealed record PackContentUse(string Type, string Index, string Change, string Name);

public sealed record PackAffectedCharacter(Guid Id, Guid CampaignId, string Name, string? Owner, IReadOnlyList<PackContentUse> Uses);

public sealed record PackChangePlan(string PackId, string Version, string? PreviousVersion)
{
    public string Name { get; init; } = string.Empty;

    public IReadOnlyList<PackElementRef> Added { get; init; } = [];

    public IReadOnlyList<PackElementRef> Changed { get; init; } = [];

    public IReadOnlyList<PackElementRef> Removed { get; init; } = [];

    public IReadOnlyList<PackRenameRef> Renamed { get; init; } = [];

    public IReadOnlyList<PackAffectedCharacter> Affected { get; init; } = [];

    public string Kind { get; init; } = nameof(Domain.Catalog.ContentPackKind.Content);

    public string? Language { get; init; }

    public IReadOnlyList<string> Translates { get; init; } = [];

    public IReadOnlyDictionary<string, int>? Translated { get; init; }

    public IReadOnlyList<PackElementRef> TranslationsWithoutTarget { get; init; } = [];
}

using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed class SubclassLevel
{
    public required string Index { get; init; }

    public required string SubclassIndex { get; init; }

    public int Level { get; init; }

    public IReadOnlyList<string> FeatureIndexes { get; init; } = [];

    public string? GrantsJson { get; init; }

    public OptionGrants Grants => LevelChoiceJson.ParseGrants(GrantsJson);

    public string Source { get; init; } = Dnd5eCatalogSources.Srd;
}

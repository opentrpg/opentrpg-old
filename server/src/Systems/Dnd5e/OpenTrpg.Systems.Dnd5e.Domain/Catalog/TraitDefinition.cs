using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed class TraitDefinition
{
    public required string Index { get; init; }

    public required string Name { get; init; }

    public IReadOnlyList<string> Description { get; init; } = [];

    public IReadOnlyList<string> RaceIndexes { get; init; } = [];

    public IReadOnlyList<string> SubraceIndexes { get; init; } = [];

    public string? ResourceJson { get; init; }

    public OptionResource? Resource => LevelChoiceJson.ParseResource(ResourceJson);

    public string? TriggersJson { get; init; }

    public IReadOnlyList<TriggerRule> Triggers => TriggerRule.ParseList(TriggersJson);

    public string Source { get; init; } = Dnd5eCatalogSources.Srd;

    public string? ProvenanceJson { get; init; }
}

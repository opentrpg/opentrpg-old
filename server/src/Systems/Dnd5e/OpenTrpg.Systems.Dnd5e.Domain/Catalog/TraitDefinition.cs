using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed class TraitDefinition
{
    public required string Index { get; init; }

    public required string Name { get; init; }

    public string LocalizedJson { get; init; } = LocalizedText.Empty;

    public IReadOnlyList<string> Description { get; init; } = [];

    public IReadOnlyList<string> RaceIndexes { get; init; } = [];

    public IReadOnlyList<string> SubraceIndexes { get; init; } = [];

    public string? ResourceJson { get; init; }

    public OptionResource? Resource => LevelChoiceJson.ParseResource(ResourceJson, Source);

    public string? TriggersJson { get; init; }

    public IReadOnlyList<TriggerRule> Triggers => TriggerRule.ParseList(TriggersJson);

    public string? CountersJson { get; init; }

    public CounterSet Counters => CounterSet.Parse(CountersJson, Source);

    public string Source { get; init; } = Dnd5eCatalogSources.Srd;

    public string? ProvenanceJson { get; init; }
}

using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed class BackgroundDefinition
{
    public required string Index { get; init; }

    public required string Name { get; init; }

    public string LocalizedJson { get; init; } = LocalizedText.Empty;

    public string FeatureName { get; init; } = string.Empty;

    public IReadOnlyList<string> FeatureDescription { get; init; } = [];

    public string StartingEquipmentText { get; init; } = string.Empty;

    public string? StartingEquipmentJson { get; init; }

    public StartingEquipment? StartingEquipment => Catalog.StartingEquipment.Parse(StartingEquipmentJson);

    public string? ChoicesJson { get; init; }

    public RaceChoices Choices => RaceChoices.Parse(ChoicesJson) with { TextSource = Source };

    public string? PersonalityJson { get; init; }

    public BackgroundPersonality? Personality => BackgroundPersonality.Parse(PersonalityJson);

    public string? OptionalTablesJson { get; init; }

    public IReadOnlyList<BackgroundTable> OptionalTables => BackgroundTable.ParseList(OptionalTablesJson);

    public string Source { get; init; } = Dnd5eCatalogSources.Srd;

    public string? ProvenanceJson { get; init; }
}

using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed class SubraceDefinition
{
    public required string Index { get; init; }

    public required string RaceIndex { get; init; }

    public required string Name { get; init; }

    public string LocalizedJson { get; init; } = LocalizedText.Empty;

    public string Description { get; init; } = string.Empty;

    public string AbilityBonusesJson { get; init; } = "[]";

    public IReadOnlyList<string> TraitIndexes { get; init; } = [];

    public string? ChoicesJson { get; init; }

    public RaceChoices Choices => RaceChoices.Parse(ChoicesJson) with { TextSource = Source };

    public IReadOnlyList<string> Resistances { get; init; } = [];

    public int? Speed { get; init; }

    public string? GrantsJson { get; init; }

    public OptionGrants Grants => LevelChoiceJson.ParseGrants(GrantsJson);

    public string? HeightWeightJson { get; init; }

    public HeightWeightTable? HeightWeight => HeightWeightTable.Parse(HeightWeightJson);

    public string Source { get; init; } = Dnd5eCatalogSources.Srd;

    public string? ProvenanceJson { get; init; }
}

using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed class RaceDefinition
{
    public required string Index { get; init; }

    public required string Name { get; init; }

    public string LocalizedJson { get; init; } = LocalizedText.Empty;

    public int Speed { get; init; }

    public string Size { get; init; } = string.Empty;

    public string AbilityBonusesJson { get; init; } = "[]";

    public IReadOnlyList<string> TraitIndexes { get; init; } = [];

    public IReadOnlyList<string> Languages { get; init; } = [];

    public string Age { get; init; } = string.Empty;

    public string Alignment { get; init; } = string.Empty;

    public string SizeDescription { get; init; } = string.Empty;

    public IReadOnlyList<string> SubraceIndexes { get; init; } = [];

    public string? ChoicesJson { get; init; }

    public RaceChoices Choices => RaceChoices.Parse(ChoicesJson) with { TextSource = Source };

    public IReadOnlyList<string> Resistances { get; init; } = [];

    public string? GrantsJson { get; init; }

    public OptionGrants Grants => LevelChoiceJson.ParseGrants(GrantsJson);

    public string? HeightWeightJson { get; init; }

    public HeightWeightTable? HeightWeight => HeightWeightTable.Parse(HeightWeightJson);

    public string Source { get; init; } = Dnd5eCatalogSources.Srd;

    public string? ProvenanceJson { get; init; }
}

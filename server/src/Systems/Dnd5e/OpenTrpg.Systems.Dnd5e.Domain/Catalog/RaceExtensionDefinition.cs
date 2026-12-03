using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed class RaceExtensionDefinition
{
    public required string Id { get; init; }

    public required string RaceIndex { get; init; }

    public IReadOnlyList<string> TraitIndexes { get; init; } = [];

    public string? GrantsJson { get; init; }

    public OptionGrants Grants => LevelChoiceJson.ParseGrants(GrantsJson);

    public string? HeightWeightJson { get; init; }

    public HeightWeightTable? HeightWeight => HeightWeightTable.Parse(HeightWeightJson);

    public required string Source { get; init; }

    public static string IdFor(string source, string raceIndex) => $"{source}:{raceIndex}";
}

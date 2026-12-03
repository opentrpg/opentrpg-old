using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed class ClassLevel
{
    public const int SpellSlotLevels = 9;

    public required string Index { get; init; }

    public required string ClassIndex { get; init; }

    public int Level { get; init; }

    public int ProfBonus { get; init; }

    public int AbilityScoreBonuses { get; init; }

    public IReadOnlyList<string> FeatureIndexes { get; init; } = [];

    public string ClassSpecificJson { get; init; } = "{}";

    public int? CantripsKnown { get; init; }

    public int? SpellsKnown { get; init; }

    public IReadOnlyList<int> SpellSlots { get; init; } = new int[SpellSlotLevels];

    public string Source { get; init; } = Dnd5eCatalogSources.Srd;
}

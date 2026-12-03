using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed class SubclassDefinition
{
    public required string Index { get; init; }

    public required string ClassIndex { get; init; }

    public required string Name { get; init; }

    public string LocalizedJson { get; init; } = LocalizedText.Empty;

    public string Flavor { get; init; } = string.Empty;

    public IReadOnlyList<string> Description { get; init; } = [];

    public string? SpellcastingJson { get; init; }

    public SubclassSpellcasting? Spellcasting => SubclassSpellcasting.Parse(SpellcastingJson);

    public string? ExpandedSpellListJson { get; init; }

    public IReadOnlyList<ExpandedSpell> ExpandedSpellList => ExpandedSpell.Parse(ExpandedSpellListJson);

    public IReadOnlySet<string> ExpandedSpellIndexes => ExpandedSpellList.Select(s => s.Index).ToHashSet(StringComparer.Ordinal);

    public IReadOnlyList<string> ExpandedSpellTags => ExpandedSpell.ParseTags(ExpandedSpellListJson);

    public bool Expands(SpellDefinition spell)
    {
        ArgumentNullException.ThrowIfNull(spell);
        return ExpandedSpellIndexes.Contains(spell.Index) || (spell.Tags.Count > 0 && spell.Tags.Any(ExpandedSpellTags.Contains));
    }

    public string? PrerequisitesJson { get; init; }

    public OptionPrerequisites Prerequisites => LevelChoiceJson.ParsePrerequisites(PrerequisitesJson);

    public string? PrerequisitesText { get; init; }

    public string? PanelJson { get; init; }

    public IReadOnlyList<PanelRow> Panel => PanelRow.ParseAll(PanelJson);

    public string Source { get; init; } = Dnd5eCatalogSources.Srd;

    public string? ProvenanceJson { get; init; }
}

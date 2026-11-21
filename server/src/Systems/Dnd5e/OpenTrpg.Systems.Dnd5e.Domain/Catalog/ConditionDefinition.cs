using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed class ConditionDefinition
{
    public required string Index { get; init; }

    public required string Name { get; init; }

    /// <summary>Names in the languages of the interface (<c>localizedNames</c> of a content pack, ADR 0013), as JSON; null without them.</summary>
    public string? LocalizedNamesJson { get; init; }

    public IReadOnlyList<string> Description { get; init; } = [];

    /// <summary>"srd" or the id of the content pack that defines the condition.</summary>
    public string Source { get; init; } = Dnd5eCatalogSources.Srd;
}

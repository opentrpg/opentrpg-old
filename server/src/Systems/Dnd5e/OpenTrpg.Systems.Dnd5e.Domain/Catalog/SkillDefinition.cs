using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed class SkillDefinition
{
    public required string Index { get; init; }

    public required string Name { get; init; }

    public required string AbilityIndex { get; init; }

    public IReadOnlyList<string> Description { get; init; } = [];
}

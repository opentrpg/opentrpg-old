namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed class SpellTag
{
    public const int MaxTagsPerSpell = 20;

    public required string Tag { get; init; }

    public required string SpellIndex { get; init; }

    public required string Source { get; init; }
}

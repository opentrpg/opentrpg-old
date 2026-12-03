using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed class SpellDefinition
{
    public required string Index { get; init; }

    public required string Name { get; init; }

    public string LocalizedJson { get; init; } = LocalizedText.Empty;

    public string SearchText { get; init; } = string.Empty;

    public static IReadOnlyList<string> SearchFields { get; } = [nameof(Name)];

    public int Level { get; init; }

    public string School { get; init; } = string.Empty;

    public string CastingTime { get; init; } = string.Empty;

    public string Range { get; init; } = string.Empty;

    public IReadOnlyList<string> Components { get; init; } = [];

    public string? Material { get; init; }

    public string Duration { get; init; } = string.Empty;

    public bool Concentration { get; init; }

    public bool Ritual { get; init; }

    public bool IsConcentration => SpellFlags.Concentration(Concentration, Duration);

    public bool IsRitual => SpellFlags.Ritual(Ritual, CastingTime);

    public string? Trigger { get; init; }

    public string? Sound { get; init; }

    public IReadOnlyList<string> Description { get; init; } = [];

    public IReadOnlyList<string> HigherLevel { get; init; } = [];

    private IReadOnlyList<string> _classIndexes = [];

    public IReadOnlyList<string> ClassIndexes { get => _classIndexes; init => _classIndexes = value; }

    public SpellDefinition WithClassIndexes(IReadOnlyList<string> classIndexes)
    {
        var copy = (SpellDefinition)MemberwiseClone();
        copy._classIndexes = classIndexes;
        return copy;
    }

    public IReadOnlyList<string> SubclassIndexes { get; init; } = [];

    private IReadOnlyList<string> _tags = [];

    public IReadOnlyList<string> Tags { get => _tags; init => _tags = value; }

    public SpellDefinition WithTags(IReadOnlyList<string> tags)
    {
        var copy = (SpellDefinition)MemberwiseClone();
        copy._tags = tags;
        return copy;
    }

    public string? AttackType { get; init; }

    public string? DamageJson { get; init; }

    public string? HealJson { get; init; }

    public string? DcAbility { get; init; }

    public SpellCategory Category { get; init; } = SpellCategory.Utility;

    public string Source { get; init; } = Dnd5eCatalogSources.Srd;

    public string? ProvenanceJson { get; init; }
}

using OpenTrpg.Core.Domain.Catalog;
namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed class CreatureDefinition
{
    public const int TypeMaxLength = 40;

    public required string Index { get; init; }

    public required string Name { get; init; }

    public string LocalizedJson { get; init; } = LocalizedText.Empty;

    public required string Type { get; init; }

    public string? Subtype { get; init; }

    public required string Size { get; init; }

    public double ChallengeRating { get; init; }

    public required string DataJson { get; init; }

    public string Source { get; init; } = Dnd5eCatalogSources.Srd;

    public string? ProvenanceJson { get; init; }

    public bool CompanionOnly { get; init; }

    public string? SameAs { get; init; }

    public string SearchText { get; init; } = string.Empty;

    public static IReadOnlyList<string> SearchFields { get; } = [nameof(Name)];
}

public sealed class RuleDefinition
{
    public const int CategoryMaxLength = 40;
    public const int MaxTags = 20;

    public required string Index { get; init; }

    public required string Title { get; init; }

    public string LocalizedJson { get; init; } = LocalizedText.Empty;

    public required string Category { get; init; }

    public IReadOnlyList<string> Body { get; init; } = [];

    public IReadOnlyList<string> Tags { get; init; } = [];

    public required string Source { get; init; }

    public string? ProvenanceJson { get; init; }

    public string SearchText { get; init; } = string.Empty;

    public static IReadOnlyList<string> SearchFields { get; } = [nameof(Title), nameof(Tags)];
}

public sealed class ReferenceEntry
{
    public const int KindMaxLength = 40;

    public const string Languages = "languages";
    public const string WeaponProperties = "weaponProperties";
    public const string EquipmentCategories = "equipmentCategories";
    public const string DamageTypes = "damageTypes";
    public const string MagicSchools = "magicSchools";
    public const string Tools = "tools";
    public const string SpellTags = "spellTags";
    public const string ArmorProperties = "armorProperties";

    public static readonly IReadOnlyList<string> Kinds = [Languages, WeaponProperties, EquipmentCategories, DamageTypes, MagicSchools, Tools, SpellTags, ArmorProperties];

    public required string Kind { get; init; }

    public required string Index { get; init; }

    public required string Name { get; init; }

    public string LocalizedJson { get; init; } = LocalizedText.Empty;

    public string DescriptionJson { get; init; } = "[]";

    public required string Source { get; init; }

    public string? ProvenanceJson { get; init; }
}

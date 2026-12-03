using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public static class DamageTypes
{
    public static IReadOnlyList<string> All { get; } =
        ["acid", "bludgeoning", "cold", "fire", "force", "lightning", "necrotic", "piercing", "poison", "psychic", "radiant", "slashing", "thunder"];

    public static string Spanish(string type) => type switch
    {
        "acid" => Strings.CatalogDamageAcid,
        "bludgeoning" => Strings.CatalogDamageBludgeoning,
        "cold" => Strings.CatalogDamageCold,
        "fire" => Strings.CatalogDamageFire,
        "force" => Strings.CatalogDamageForce,
        "lightning" => Strings.CatalogDamageLightning,
        "necrotic" => Strings.CatalogDamageNecrotic,
        "piercing" => Strings.CatalogDamagePiercing,
        "poison" => Strings.CatalogDamagePoison,
        "psychic" => Strings.CatalogDamagePsychic,
        "radiant" => Strings.CatalogDamageRadiant,
        "slashing" => Strings.CatalogDamageSlashing,
        "thunder" => Strings.CatalogDamageThunder,
        _ => type,
    };

    public static IReadOnlyList<string> Conditions { get; } =
    [
        "blinded", "charmed", "deafened", "exhaustion", "frightened", "grappled", "incapacitated", "invisible", "paralyzed",
        "petrified", "poisoned", "prone", "restrained", "stunned", "unconscious",
    ];

    public static IReadOnlyList<string> Sizes { get; } = ["tiny", "small", "medium", "large", "huge", "gargantuan"];
}

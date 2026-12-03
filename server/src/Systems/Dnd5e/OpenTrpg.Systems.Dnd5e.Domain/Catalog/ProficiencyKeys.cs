using System.Globalization;
using System.Text.Json;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public static class ClassFeatures
{
    public const string Spellcasting = "spellcasting";

    public const string PactMagic = "pactMagic";

    public static IReadOnlyList<string> All { get; } = [Spellcasting, PactMagic];
}

public static class ProficiencyKeys
{
    public const string LightArmor = "light-armor";
    public const string MediumArmor = "medium-armor";
    public const string HeavyArmor = "heavy-armor";
    public const string AllArmor = "all-armor";
    public const string Shields = "shields";
    public const string ExoticArmor = "exotic-armor";
    public const string SimpleWeapons = "simple-weapons";
    public const string MartialWeapons = "martial-weapons";
    public const string ExoticWeapons = "exotic-weapons";
    public const string SimpleFirearms = "simple-firearms";
    public const string MartialFirearms = "martial-firearms";
    public const string ExoticFirearms = "exotic-firearms";
    public const string Bombs = "bombs";

    public const string BombProperty = "bomb";

    public const string FirearmProperty = "firearm";

    public const string ExoticProperty = "exotic";

    public static IReadOnlyList<string> Armor { get; } = [LightArmor, MediumArmor, HeavyArmor, Shields, ExoticArmor];

    public static IReadOnlyList<string> Weapons { get; } =
        [SimpleWeapons, MartialWeapons, ExoticWeapons, SimpleFirearms, MartialFirearms, ExoticFirearms, Bombs];

    public static string? NormalizeArmor(string value)
    {
        var key = value.Trim().ToLowerInvariant();
        return key switch
        {
            "light" or LightArmor => LightArmor,
            "medium" or MediumArmor => MediumArmor,
            "heavy" or HeavyArmor => HeavyArmor,
            "shield" or Shields => Shields,
            "exotic" or ExoticArmor => ExoticArmor,
            "all" or AllArmor => AllArmor,
            _ => null,
        };
    }

    public static string NormalizeWeapon(string value)
    {
        var key = value.Trim().ToLowerInvariant();
        return key switch
        {
            "simple" or SimpleWeapons => SimpleWeapons,
            "martial" or MartialWeapons => MartialWeapons,
            "exotic" or ExoticWeapons => ExoticWeapons,
            "bomb" or Bombs => Bombs,
            _ => key,
        };
    }

    public static bool HasArmor(IEnumerable<string> keys, string armor)
    {
        ArgumentNullException.ThrowIfNull(keys);
        var list = keys.ToList();
        return list.Contains(armor, StringComparer.Ordinal)
            || (armor != Shields && armor != ExoticArmor && list.Contains(AllArmor, StringComparer.Ordinal));
    }

    public static IReadOnlyList<string> WeaponGroups(string? subcategory, IEnumerable<string>? properties)
    {
        var props = (properties ?? []).Select(p => p.Trim().ToLowerInvariant()).ToHashSet(StringComparer.Ordinal);
        if (props.Contains(BombProperty))
        {
            return [Bombs];
        }

        var category = (subcategory ?? string.Empty).Trim().Split(' ', 2)[0].ToLowerInvariant();
        if (category is not ("simple" or "martial" or "exotic"))
        {
            return [];
        }

        return props.Contains(FirearmProperty) ? [$"{category}-firearms"] : [$"{category}-weapons"];
    }

    public static IReadOnlyList<string> ForItem(string index, bool armor, string? subcategory, IEnumerable<string>? properties)
    {
        var keys = new List<string> { index, index + "s" };
        var dash = index.IndexOf('-', StringComparison.Ordinal);
        if (dash > 0)
        {
            keys.Add(index[..dash] + "s" + index[dash..]);
        }

        if (!armor)
        {
            keys.AddRange(WeaponGroups(subcategory, properties));
        }
        else if (NormalizeArmor((subcategory ?? string.Empty).Trim().Split(' ', 2)[0]) is { } weight)
        {
            keys.Add(weight);
            if (weight is not (Shields or ExoticArmor))
            {
                keys.Add(AllArmor);
            }
        }

        return keys.Distinct(StringComparer.Ordinal).ToList();
    }

    public static string Describe(string key) => key switch
    {
        LightArmor => Strings.CatalogProficiencyLightArmor,
        MediumArmor => Strings.CatalogProficiencyMediumArmor,
        HeavyArmor => Strings.CatalogProficiencyHeavyArmor,
        AllArmor => Strings.CatalogProficiencyAllArmor,
        Shields => Strings.CatalogProficiencyShields,
        ExoticArmor => Strings.CatalogProficiencyExoticArmor,
        SimpleWeapons => Strings.CatalogProficiencySimpleWeapons,
        MartialWeapons => Strings.CatalogProficiencyMartialWeapons,
        ExoticWeapons => Strings.CatalogProficiencyExoticWeapons,
        SimpleFirearms => Strings.CatalogProficiencySimpleFirearms,
        MartialFirearms => Strings.CatalogProficiencyMartialFirearms,
        ExoticFirearms => Strings.CatalogProficiencyExoticFirearms,
        Bombs => Strings.CatalogProficiencyBombs,
        _ => key,
    };
}

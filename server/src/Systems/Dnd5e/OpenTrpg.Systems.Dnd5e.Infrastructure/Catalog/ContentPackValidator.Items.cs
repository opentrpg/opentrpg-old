using System.Text.Json;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    public static readonly IReadOnlyList<string> WeaponCategories = ["simple", "martial", "exotic"];

    public static readonly IReadOnlyList<string> WeaponRanges = ["melee", "ranged"];

    public static readonly IReadOnlyList<string> ArmorCategories = ["light", "medium", "heavy", "shield"];

    private static readonly JsonSerializerOptions SystemDataOptions = new(JsonSerializerDefaults.Web)
    {
        DefaultIgnoreCondition = System.Text.Json.Serialization.JsonIgnoreCondition.WhenWritingNull,
    };

    private static ItemCategory? ImpliedCategory(PackItemJson item) =>
        item.Weapon is not null ? ItemCategory.Weapon
        : item.Armor is { Category: { } armor } ? (string.Equals(armor.Trim(), "shield", StringComparison.OrdinalIgnoreCase) ? ItemCategory.Shield : ItemCategory.Armor)
        : item.Tool == true ? ItemCategory.Tool
        : item.Ammunition == true ? ItemCategory.Consumable
        : null;

    private Dictionary<string, object?> AlternateProfile(string path, PackAlternateWeaponJson alternate)
    {
        var profile = new Dictionary<string, object?>(StringComparer.Ordinal);
        if (NullableText($"{path}.name", alternate.Name, ItemLimits.NameMaxLength) is { } name)
        {
            profile["name"] = name;
        }

        if (alternate.Range?.Trim().ToLowerInvariant() is { Length: > 0 } range)
        {
            if (WeaponRanges.Contains(range))
            {
                profile["range"] = range;
            }
            else
            {
                AddError($"{path}.range", Strings.PackRangeMeleeOrRanged);
            }
        }

        profile["damage"] = RequiredText($"{path}.damage", alternate.Damage, ItemLimits.DiceMaxLength);
        if (NullableText($"{path}.damageType", alternate.DamageType, ItemLimits.DamageTypeMaxLength) is { } type)
        {
            profile["damageType"] = type.ToLowerInvariant();
        }

        if (NullableText($"{path}.versatileDamage", alternate.VersatileDamage, ItemLimits.DiceMaxLength) is { } versatile)
        {
            profile["versatileDamage"] = versatile;
        }

        var properties = TextList($"{path}.properties", alternate.Properties, ItemLimits.MaxListEntries, ItemLimits.PropertyMaxLength)
            .Select(p => p.ToLowerInvariant())
            .ToList();
        if (properties.Count > 0)
        {
            profile["properties"] = properties;
        }

        if (OptionalInt($"{path}.rangeNormal", alternate.RangeNormal, 0, ItemLimits.MaxRange) is { } normal)
        {
            profile["rangeNormal"] = normal;
        }

        if (OptionalInt($"{path}.rangeLong", alternate.RangeLong, 0, ItemLimits.MaxRange) is { } far)
        {
            profile["rangeLong"] = far;
        }

        return profile;
    }

    private ItemTemplateData WeaponSection(string path, PackItemJson item, PackWeaponJson weapon, bool flatWeapon, Dictionary<string, object?> systemData, ItemTemplateData data)
    {
        if (flatWeapon)
        {
            AddError($"{path}.weapon", Strings.PackWeaponConflict);
        }

        var category = weapon.Category?.Trim().ToLowerInvariant();
        if (category is null || !WeaponCategories.Contains(category))
        {
            AddError($"{path}.weapon.category", Strings.PackWeaponCategoryInvalid);
            category = "simple";
        }

        var range = weapon.Range?.Trim().ToLowerInvariant();
        if (range is null || !WeaponRanges.Contains(range))
        {
            AddError($"{path}.weapon.range", Strings.PackRangeMeleeOrRanged);
            range = "melee";
        }

        var damage = RequiredText($"{path}.weapon.damage", weapon.Damage, ItemLimits.DiceMaxLength);
        var properties = TextList($"{path}.weapon.properties", weapon.Properties, ItemLimits.MaxListEntries, ItemLimits.PropertyMaxLength)
            .Select(p => p.ToLowerInvariant())
            .ToList();
        if (item.Firearm is not null && !properties.Contains("firearm"))
        {
            properties.Add("firearm");
        }

        if (NullableText($"{path}.weapon.special", weapon.Special, LongTextMaxLength) is { } special)
        {
            systemData["special"] = special;
        }

        if (weapon.AddAbilityToDamage is { } addAbility)
        {
            systemData["addAbilityToDamage"] = addAbility;
        }

        if (weapon.Requires is { Count: > 0 } requires)
        {
            var minimums = new Dictionary<string, int>(StringComparer.Ordinal);
            foreach (var (ability, minimum) in requires)
            {
                var key = ability.Trim().ToLowerInvariant();
                if (!Abilities.IsValid(key))
                {
                    AddError($"{path}.weapon.requires.{ability}", Strings.PackAbilityUnknownHint);
                }
                else if (RequiredInt($"{path}.weapon.requires.{ability}", minimum, 1, 30) is { } value)
                {
                    minimums[key] = value;
                }
            }

            systemData["requires"] = minimums;
        }

        if (weapon.Alternate is { } alternate)
        {
            systemData["alternate"] = AlternateProfile($"{path}.weapon.alternate", alternate);
        }

        data = data with
        {
            Subcategory = data.Subcategory.Length > 0 ? data.Subcategory : $"{char.ToUpperInvariant(category[0])}{category[1..]} {char.ToUpperInvariant(range[0])}{range[1..]}",
            DamageDice = damage.Length == 0 ? null : damage,
            DamageType = RequiredText($"{path}.weapon.damageType", weapon.DamageType, ItemLimits.DamageTypeMaxLength).ToLowerInvariant() is { Length: > 0 } type ? type : null,
            VersatileDice = NullableText($"{path}.weapon.versatileDamage", weapon.VersatileDamage, ItemLimits.DiceMaxLength),
            Properties = properties,
            RangeNormal = OptionalInt($"{path}.weapon.rangeNormal", weapon.RangeNormal, 0, ItemLimits.MaxRange),
            RangeLong = OptionalInt($"{path}.weapon.rangeLong", weapon.RangeLong, 0, ItemLimits.MaxRange),
        };

        return data;
    }
}

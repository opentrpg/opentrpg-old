using System.Text.Json;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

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
        item.Weapon is not null || item.Modes is not null ? ItemCategory.Weapon
        : item.Armor is { Category: { } armor } ? (string.Equals(armor.Trim(), "shield", StringComparison.OrdinalIgnoreCase) ? ItemCategory.Shield : ItemCategory.Armor)
        : item.Tool == true ? ItemCategory.Tool
        : item.Ammunition == true ? ItemCategory.Consumable
        : null;

    private Dnd5eItemData WeaponSection(string path, PackItemJson item, PackWeaponJson weapon, bool flatWeapon, Dictionary<string, object?> systemData, Dnd5eItemData data)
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

        var damage = RequiredText($"{path}.weapon.damage", weapon.Damage, Dnd5eItemLimits.DiceMaxLength);
        var properties = TextList($"{path}.weapon.properties", weapon.Properties, ItemLimits.MaxListEntries, Dnd5eItemLimits.PropertyMaxLength)
            .Select(p => p.ToLowerInvariant())
            .ToList();
        if (item.Firearm is not null && !properties.Contains("firearm"))
        {
            properties.Add("firearm");
        }

        if (NullableText($"{path}.weapon.special", weapon.Special, LongTextMaxLength, TextKind.Rich) is { } special)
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

        data = data with
        {
            Subcategory = data.Subcategory.Length > 0 ? data.Subcategory : $"{char.ToUpperInvariant(category[0])}{category[1..]} {char.ToUpperInvariant(range[0])}{range[1..]}",
            DamageDice = damage.Length == 0 ? null : damage,
            DamageType = RequiredText($"{path}.weapon.damageType", weapon.DamageType, Dnd5eItemLimits.DamageTypeMaxLength).ToLowerInvariant() is { Length: > 0 } type ? type : null,
            VersatileDice = NullableText($"{path}.weapon.versatileDamage", weapon.VersatileDamage, Dnd5eItemLimits.DiceMaxLength),
            Properties = properties,
            RangeNormal = OptionalInt($"{path}.weapon.rangeNormal", weapon.RangeNormal, 0, Dnd5eItemLimits.MaxRange),
            RangeLong = OptionalInt($"{path}.weapon.rangeLong", weapon.RangeLong, 0, Dnd5eItemLimits.MaxRange),
        };

        return data;
    }
}

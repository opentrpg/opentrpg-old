using OpenTrpg.Core.Application.Common;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private Dnd5eItemData ModesSection(string path, PackItemJson item, bool flatWeapon, Dictionary<string, object?> systemData, Dnd5eItemData data)
    {
        if (item.Modes is not { } modes)
        {
            if (item.DefaultMode is not null || item.SwitchCost is not null || item.SwitchText is not null)
            {
                AddError($"{path}.modes", Strings.PackItemModesRequired);
            }

            return data;
        }

        if (item.Weapon is not null)
        {
            AddError($"{path}.modes", Strings.PackItemWeaponAndModes);
        }
        else if (flatWeapon)
        {
            AddError($"{path}.modes", Strings.PackWeaponConflict);
        }

        if (modes.Count is < ItemModeSet.MinModes or > ItemModeSet.MaxModes)
        {
            AddError($"{path}.modes", string.Format(Strings.PackItemModesCount, ItemModeSet.MinModes, ItemModeSet.MaxModes));
        }

        var stored = new List<Dictionary<string, object?>>();
        var stats = new Dictionary<string, Dnd5eItemData>(StringComparer.Ordinal);
        ForEach($"{path}.modes", modes, (modePath, mode) =>
        {
            var key = ModeKey($"{modePath}.key", mode.Key);
            if (key is not null && stats.ContainsKey(key))
            {
                AddError($"{modePath}.key", string.Format(Strings.PackItemModeKeyDuplicate, key));
                key = null;
            }

            var name = RequiredText($"{modePath}.name", mode.Name, NameMaxLength);
            if (mode.Weapon is null)
            {
                AddError($"{modePath}.weapon", Strings.PackRequiredField);
                return;
            }

            var rules = new Dictionary<string, object?>(StringComparer.Ordinal);
            var modeData = WeaponSection(modePath, item, mode.Weapon, false, rules, data with { Subcategory = string.Empty });
            var entry = new Dictionary<string, object?>(StringComparer.Ordinal) { ["key"] = key ?? string.Empty, ["name"] = name, ["weapon"] = ModeWeapon(modeData, rules) };
            if (Nested(modePath, mode, mode.Localized) is { } localized)
            {
                entry["localized"] = localized;
            }

            if (Reference($"{modePath}.proficiencyAs", mode.ProficiencyAs?.ToLowerInvariant()) is { } proficiency)
            {
                entry["proficiencyAs"] = proficiency;
            }

            var modifiers = ItemModifiers($"{modePath}.modifiers", mode.Modifiers);
            if (modifiers.Count > 0)
            {
                entry["modifiers"] = modifiers.Select(m => new Dictionary<string, object?> { ["kind"] = m.Kind.ToString(), ["target"] = m.Target, ["value"] = m.Value }).ToList();
            }

            stored.Add(entry);
            if (key is not null)
            {
                stats[key] = modeData;
            }
        });

        var defaultMode = item.DefaultMode?.Trim();
        if (string.IsNullOrEmpty(defaultMode))
        {
            AddError($"{path}.defaultMode", Strings.PackRequiredField);
        }
        else if (!stats.ContainsKey(defaultMode))
        {
            AddError($"{path}.defaultMode", string.Format(Strings.PackItemDefaultModeUnknown, string.Join(", ", stats.Keys)));
        }

        var cost = SwitchCostOf($"{path}.switchCost", item.SwitchCost);
        var text = NullableText($"{path}.switchText", item.SwitchText, ItemModeSet.SwitchTextMaxLength);
        if (cost == SwitchCost.Custom && text is null)
        {
            AddError($"{path}.switchText", Strings.PackSwitchTextRequired);
        }
        else if (cost != SwitchCost.Custom && text is not null)
        {
            AddError($"{path}.switchText", Strings.PackSwitchTextOnlyCustom);
        }

        systemData[ItemModeSet.ModesKey] = stored;
        systemData[ItemModeSet.DefaultModeKey] = defaultMode ?? string.Empty;
        systemData[ItemModeSet.SwitchCostKey] = cost.ToString();
        if (text is not null)
        {
            systemData[ItemModeSet.SwitchTextKey] = text;
        }

        var main = (defaultMode is null ? null : stats.GetValueOrDefault(defaultMode)) ?? stats.Values.FirstOrDefault();
        return main is null ? data : data with
        {
            Subcategory = data.Subcategory.Length > 0 ? data.Subcategory : main.Subcategory,
            DamageDice = main.DamageDice,
            DamageType = main.DamageType,
            VersatileDice = main.VersatileDice,
            Properties = main.Properties,
            RangeNormal = main.RangeNormal,
            RangeLong = main.RangeLong,
        };
    }

    private string? ModeKey(string path, string? value)
    {
        var key = RequiredText(path, value, IndexMaxLength);
        if (key.Length > 0 && !IndexPattern().IsMatch(key))
        {
            AddError(path, Strings.PackKeyLowercaseChars);
            return null;
        }

        return key.Length == 0 ? null : key;
    }

    private SwitchCost SwitchCostOf(string path, string? value)
    {
        if (string.IsNullOrWhiteSpace(value))
        {
            return SwitchCost.None;
        }

        if (!EnumNames.TryParse<SwitchCost>(value.Trim(), out var cost))
        {
            AddError(path, string.Format(Strings.PackAllowedValues, string.Join(", ", Enum.GetNames<SwitchCost>())));
        }

        return cost;
    }

    private static Dictionary<string, object?> ModeWeapon(Dnd5eItemData stats, Dictionary<string, object?> rules)
    {
        var weapon = new Dictionary<string, object?>(rules, StringComparer.Ordinal)
        {
            ["subcategory"] = stats.Subcategory,
            ["properties"] = stats.Properties,
        };
        var damage = new Dictionary<string, object?>(StringComparer.Ordinal);
        foreach (var (name, value) in new[] { ("dice", stats.DamageDice), ("type", stats.DamageType), ("versatile", stats.VersatileDice) })
        {
            if (value is not null)
            {
                damage[name] = value;
            }
        }

        weapon["damage"] = damage;
        if (stats.RangeNormal is { } normal)
        {
            weapon["range"] = stats.RangeLong is { } far
                ? new Dictionary<string, object?> { ["normal"] = normal, ["long"] = far }
                : new Dictionary<string, object?> { ["normal"] = normal };
        }

        return weapon;
    }
}

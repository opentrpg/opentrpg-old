using System.Text.Json;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private Dnd5eItemData ArmorSection(string path, PackItemJson item, PackArmorJson armor, bool flatArmor, Dnd5eItemData data)
    {
        if (flatArmor)
        {
            AddError($"{path}.armor", Strings.PackArmorConflict);
        }

        if (item.Weapon is not null || item.Modes is not null)
        {
            AddError($"{path}.armor", Strings.PackItemWeaponAndArmor);
        }

        var category = armor.Category?.Trim().ToLowerInvariant();
        if (category is null || !ArmorCategories.Contains(category))
        {
            AddError($"{path}.armor.category", string.Format(Strings.PackAllowedValues, string.Join(", ", ArmorCategories)));
            category = "light";
        }

        var shield = category == "shield";
        data = data with
        {
            Subcategory = data.Subcategory.Length > 0 ? data.Subcategory : shield ? "Shield" : $"{char.ToUpperInvariant(category[0])}{category[1..]} Armor",
            ArmorClassBase = RequiredInt($"{path}.armor.baseAc", armor.BaseAc, 0, Dnd5eItemLimits.MaxArmorClass),
            AddDexModifier = shield ? null : armor.DexBonus ?? category != "heavy",
            MaxDexBonus = OptionalInt($"{path}.armor.maxDexBonus", armor.MaxDexBonus, 0, Dnd5eItemLimits.MaxDexBonus) ?? (category == "medium" ? 2 : null),
            StrengthMinimum = OptionalInt($"{path}.armor.strMin", armor.StrMin, 0, Dnd5eItemLimits.MaxStrengthMinimum),
            StealthDisadvantage = armor.StealthDisadvantage ?? false,
        };
        if (armor.Exotic == true)
        {
            if (shield)
            {
                AddError($"{path}.armor.exotic", Strings.PackShieldNotExotic);
            }
            else if (!data.Properties.Contains(ProficiencyKeys.ExoticProperty))
            {
                data = data with { Properties = [.. data.Properties, ProficiencyKeys.ExoticProperty] };
            }
        }

        return data;
    }

    private Dnd5eItemData WithItemSections(string path, PackItemJson item, Dnd5eItemData data)
    {
        var flatWeapon = item.DamageDice is not null || item.DamageType is not null || item.VersatileDice is not null
            || item.Properties is not null || item.RangeNormal is not null || item.RangeLong is not null;
        var flatArmor = item.ArmorClassBase is not null || item.AddDexModifier is not null || item.MaxDexBonus is not null
            || item.StrengthMinimum is not null || item.StealthDisadvantage is not null;
        var systemData = new Dictionary<string, object?>(StringComparer.Ordinal);

        if (item.Weapon is { } weapon)
        {
            data = WeaponSection(path, item, weapon, flatWeapon, systemData, data);
        }

        data = ModesSection(path, item, flatWeapon, systemData, data);

        if (item.Armor is { } armor)
        {
            data = ArmorSection(path, item, armor, flatArmor, data);
        }

        if (item.Tool == true)
        {
            systemData["tool"] = true;
        }

        if (item.Ammunition == true)
        {
            systemData["ammunition"] = true;
            data = data with { Subcategory = data.Subcategory.Length > 0 ? data.Subcategory : "Ammunition" };
        }

        if (item.Firearm is { } firearm)
        {
            if (item.Weapon is null && item.Modes is null)
            {
                AddError($"{path}.firearm", Strings.PackFirearmNeedsWeapon);
            }

            var firearmData = new Dictionary<string, object?>();
            if (OptionalInt($"{path}.firearm.reload", firearm.Reload, 1, 100) is { } reload)
            {
                firearmData["reload"] = reload;
            }

            if (OptionalInt($"{path}.firearm.misfire", firearm.Misfire, 1, 20) is { } misfire)
            {
                firearmData["misfire"] = misfire;
            }

            if (NullableText($"{path}.firearm.era", firearm.Era, ShortTextMaxLength) is { } era)
            {
                firearmData["era"] = era.ToLowerInvariant();
            }

            systemData["firearm"] = firearmData;
        }

        if (item.AttunementClasses is not null)
        {
            if (!data.RequiresAttunement)
            {
                AddError($"{path}.attunementClasses", Strings.PackOnlyWithAttunement);
            }

            var classes = new List<string>();
            ForEachText($"{path}.attunementClasses", item.AttunementClasses, (classPath, value) =>
            {
                if (Reference(classPath, value.ToLowerInvariant()) is not { } index)
                {
                    return;
                }

                if (!_classes.ContainsKey(index))
                {
                    AddError(classPath, string.Format(Strings.PackClassNotInCatalog, index));
                }
                else if (!classes.Contains(index))
                {
                    classes.Add(index);
                }
            });
            if (classes.Count > 0)
            {
                systemData["attunementClasses"] = classes;
            }
        }

        if (item.Graft is { } graft && GraftSlot($"{path}.graft", graft) is { } slot)
        {
            systemData["graft"] = new Dictionary<string, object?> { ["slot"] = slot };
        }

        if (Uses($"{path}.uses", item.Uses, item: true) is { } uses)
        {
            systemData[Dnd5eItemUses.Key] = uses;
        }

        if (SoundReference($"{path}.sound", item.Sound) is { } sound)
        {
            systemData["sound"] = sound;
        }

        return systemData.Count == 0 ? data : data with { SystemDataJson = JsonSerializer.Serialize(systemData, SystemDataOptions) };
    }
}

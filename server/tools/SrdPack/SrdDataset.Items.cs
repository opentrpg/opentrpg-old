using System.Globalization;
using System.Text.Json;
using System.Text.Json.Serialization;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Tools.SrdPack;

internal static partial class SrdDataset
{
    private static Dnd5eItemData MapEquipment(EquipmentJson e)
    {
        var categoryIndex = e.EquipmentCategory?.Index;
        var category = categoryIndex switch
        {
            "weapon" => ItemCategory.Weapon,
            "armor" when string.Equals(e.ArmorCategory, "Shield", StringComparison.OrdinalIgnoreCase) => ItemCategory.Shield,
            "armor" => ItemCategory.Armor,
            "adventuring-gear" when IsAmmunition(e) => ItemCategory.Consumable,
            "adventuring-gear" => ItemCategory.AdventuringGear,
            "tools" => ItemCategory.Tool,
            "mounts-and-vehicles" => ItemCategory.Mount,
            _ => ItemCategory.Other,
        };

        var subcategory = category switch
        {
            ItemCategory.Weapon => e.CategoryRange ?? Join(e.WeaponCategory, e.WeaponRange),
            ItemCategory.Shield => "Shield",
            ItemCategory.Armor => e.ArmorCategory is null ? null : $"{e.ArmorCategory} Armor",
            ItemCategory.AdventuringGear or ItemCategory.Consumable => e.GearCategory?.Name,
            ItemCategory.Tool => e.ToolCategory,
            ItemCategory.Mount => e.VehicleCategory,
            _ => e.EquipmentCategory?.Name,
        };

        var range = e.ThrowRange ?? (string.Equals(e.WeaponRange, "Ranged", StringComparison.OrdinalIgnoreCase) ? e.Range : null);

        var description = new List<string>(e.Desc ?? []);
        description.AddRange(e.Special ?? []);
        if (e.Quantity is > 1)
        {
            description.Add($"Sold in bundles of {e.Quantity}.");
        }

        if (e.Contents is { Count: > 0 })
        {
            description.Add("Includes: " + string.Join(", ", e.Contents.Select(c => Counted(c.Item?.Name, c.Quantity))) + ".");
        }

        if (e.Speed?.Quantity is { } speed)
        {
            description.Add($"Speed: {speed.ToString(CultureInfo.InvariantCulture)} {e.Speed.Unit}.");
        }

        if (!string.IsNullOrWhiteSpace(e.Capacity))
        {
            description.Add($"Carrying capacity: {e.Capacity}.");
        }

        return new Dnd5eItemData
        {
            Name = e.Name ?? e.Index,
            Category = category,
            Subcategory = subcategory ?? string.Empty,
            Cost = ToCopper(e.Cost?.Quantity, e.Cost?.Unit),
            WeightLb = e.Weight,
            DamageDice = e.Damage?.DamageDice,
            DamageType = e.Damage?.DamageType?.Name,
            VersatileDice = e.TwoHandedDamage?.DamageDice,
            Properties = Indexes(e.Properties),
            RangeNormal = range?.Normal,
            RangeLong = range?.Long,
            ArmorClassBase = e.ArmorClass?.Base,
            AddDexModifier = e.ArmorClass?.DexBonus,
            MaxDexBonus = e.ArmorClass?.MaxBonus,
            StrengthMinimum = e.StrMinimum is > 0 ? e.StrMinimum : null,
            StealthDisadvantage = e.StealthDisadvantage ?? false,
            Description = description,
            Modifiers = SrdItemModifiers.For(e.Index),
        };
    }

    private static bool IsAmmunition(EquipmentJson e) =>
        string.Equals(e.GearCategory?.Index, "ammunition", StringComparison.OrdinalIgnoreCase);

    private static readonly string[] ConsumableNamePrefixes = ["Potion of", "Oil of", "Elixir of", "Philter of", "Spell Scroll", "Scroll of"];

    private static bool IsMagicConsumable(MagicItemJson m) =>
        m.EquipmentCategory?.Index is "potion" or "scroll" or "ammunition"
        || (m.Name is { } name && ConsumableNamePrefixes.Any(p => name.StartsWith(p, StringComparison.OrdinalIgnoreCase)));

    private static Dnd5eItemData MapMagicItem(MagicItemJson m)
    {
        var category = IsMagicConsumable(m)
            ? ItemCategory.Consumable
            : m.EquipmentCategory?.Index switch
            {
                "weapon" => ItemCategory.Weapon,
                "armor" => ItemCategory.Armor,
                _ => ItemCategory.MagicItem,
            };

        var description = m.Desc ?? [];
        return new Dnd5eItemData
        {
            Name = m.Name ?? m.Index,
            Category = category,
            Subcategory = m.EquipmentCategory?.Name ?? string.Empty,
            Rarity = ParseRarity(m.Rarity?.Name),
            RequiresAttunement = description.Count > 0 && description[0].Contains("requires attunement", StringComparison.OrdinalIgnoreCase),
            Description = description,
            Modifiers = SrdItemModifiers.For(m.Index),
        };
    }

    private static ItemRarity? ParseRarity(string? name) =>
        name is not null && Enum.TryParse<ItemRarity>(name.Replace(" ", string.Empty, StringComparison.Ordinal), ignoreCase: true, out var rarity)
            ? rarity
            : null;
}

using System.Runtime.CompilerServices;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Domain.Items;

public static class Dnd5eItemExtensions
{
    private static readonly ConditionalWeakTable<EffectiveItem, Dnd5eItem> Effective = [];

    private static readonly ConditionalWeakTable<ItemTemplate, Parsed> Templates = [];

    private static readonly string[] ConsumableSubcategories = ["Potion", "Scroll", "Ammunition"];

    extension(EffectiveItem item)
    {
        public Dnd5eItem Dnd5e => Effective.GetValue(item, i => Dnd5eItem.Parse(i.System));

        public ItemCategory? Kind => ItemCategories.Find(item.Category);

        public bool IsConsumable => item.Kind == ItemCategory.Consumable
            || (item.Subcategory is { } sub && ConsumableSubcategories.Contains(sub, StringComparer.OrdinalIgnoreCase));

        public bool IsStackable => (item.IsConsumable || item.Kind == ItemCategory.AdventuringGear) && item.Uses is null;

        public string? EquipSlot => item.Kind is ItemCategory.Armor or ItemCategory.Shield ? item.Category : null;

        public bool IsEquippable =>
            item.Kind is ItemCategory.Weapon or ItemCategory.Armor or ItemCategory.Shield or ItemCategory.MagicItem
            || (!item.IsConsumable
                && item.Dnd5e is var rules
                && (rules.Modifiers.Count > 0 || rules.Effects.Count > 0 || rules.ArmorClassBase is not null || rules.DamageDice is not null || rules.RequiresAttunement));

        public bool IsActiveFor(CharacterItem entry)
        {
            ArgumentNullException.ThrowIfNull(entry);
            return item.Dnd5e.IsActive(entry.Equipped, entry.Attuned);
        }

        public EffectiveItem WithDnd5e(Dnd5eItem rules)
        {
            ArgumentNullException.ThrowIfNull(rules);
            var changed = item with { System = rules.ToJson() };
            Effective.AddOrUpdate(changed, rules);
            return changed;
        }
    }

    extension(ItemTemplate template)
    {
        public ItemCategory? Kind => ItemCategories.Find(template.Category);

        public Dnd5eItem Dnd5e
        {
            get
            {
                if (Templates.TryGetValue(template, out var parsed) && ReferenceEquals(parsed.Json, template.SystemJson))
                {
                    return parsed.Rules;
                }

                var rules = Dnd5eItem.Parse(template.SystemJson);
                Templates.AddOrUpdate(template, new Parsed(template.SystemJson, rules));
                return rules;
            }
        }
    }

    private sealed record Parsed(string Json, Dnd5eItem Rules);
}

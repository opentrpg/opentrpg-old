using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Application.Items;

public static class Dnd5eInventory
{
    public const int CarryCapacityPerStrength = 15;

    public static int CarryingCapacity(int strengthScore, string? size = null) => size switch
    {
        "tiny" => strengthScore * CarryCapacityPerStrength / 2,
        "large" => strengthScore * CarryCapacityPerStrength * 2,
        "huge" => strengthScore * CarryCapacityPerStrength * 4,
        "gargantuan" => strengthScore * CarryCapacityPerStrength * 8,
        _ => strengthScore * CarryCapacityPerStrength,
    };

    public static EquippedGear Gear(
        IEnumerable<CharacterItem> items,
        IReadOnlyDictionary<Guid, ItemTemplate> templates,
        Func<CharacterItem, IReadOnlyList<AppliedEnhancement>>? enhancements = null)
    {
        var entries = items
            .Where(i => i.Equipped)
            .OrderBy(i => i.SortOrder)
            .ThenBy(i => i.CreatedAt)
            .ThenBy(i => i.Id)
            .Select(i => (Entry: i, Enhanced: Enhance(i, templates, enhancements)))
            .ToList();
        var gear = EquippedGear.FromEquipped(entries.Select(e => (e.Enhanced.Item, e.Entry.Attuned)));
        if (gear.WearsArmor && entries.FirstOrDefault(e => e.Enhanced.Item.Kind == ItemCategory.Armor) is { Entry: { } armor })
        {
            gear = gear with { ArmorIndex = InventoryView.TemplateOf(templates, armor.TemplateId)?.Index };
        }

        var bonuses = entries
            .Where(e => e.Enhanced.Item.Dnd5e.IsActive(equipped: true, e.Entry.Attuned))
            .SelectMany(e => e.Enhanced.Bonuses.Select(b => new ActiveModifier(b.Label, b.Modifier, e.Enhanced.Item.Kind == ItemCategory.Weapon)))
            .ToList();
        return bonuses.Count == 0 ? gear : gear with { Modifiers = [.. gear.Modifiers, .. bonuses] };
    }

    public static EnhancedItem Enhance(CharacterItem item, IReadOnlyDictionary<Guid, ItemTemplate> templates, Func<CharacterItem, IReadOnlyList<AppliedEnhancement>>? enhancements) =>
        ItemEnhancer.Apply(ItemModes.Apply(InventoryView.Resolve(templates, item), item.ActiveMode), enhancements?.Invoke(item) ?? []);
}

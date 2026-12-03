using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters.Entities;

public sealed class EntityInstalledItems(IItemTemplateRepository itemTemplates)
{
    public async Task<Func<Guid, EquippedWeapon?>> ResolverAsync(Dnd5eCharacter owner, IEnumerable<Guid> itemIds, CancellationToken cancellationToken)
    {
        ArgumentNullException.ThrowIfNull(owner);
        var entries = owner.Items.ToDictionary(i => i.Id);
        var wanted = itemIds.Select(id => entries.GetValueOrDefault(id)).OfType<CharacterItem>().ToList();
        var templates = await InventoryView.LoadTemplatesAsync(itemTemplates, wanted.Select(i => i.TemplateId), cancellationToken);
        return id => entries.TryGetValue(id, out var entry) ? Weapon(entry, templates) : null;
    }

    public async Task<IReadOnlyList<InstalledWeapon>> LoadAsync(CharacterEntity entity, EntityRule rule, Dnd5eCharacter owner, CancellationToken cancellationToken)
    {
        ArgumentNullException.ThrowIfNull(entity);
        ArgumentNullException.ThrowIfNull(rule);
        var installed = entity.Installed;
        if (installed.Count == 0)
        {
            return [];
        }

        var resolve = await ResolverAsync(owner, installed.Select(i => i.ItemId), cancellationToken);
        var result = new List<InstalledWeapon>();
        foreach (var item in installed)
        {
            if (rule.Slot(item.SlotKey) is { } slot && resolve(item.ItemId) is { } weapon)
            {
                var enhancement = item.EnhancementIndex is { } index ? rule.Upgrades.FirstOrDefault(u => u.Index == index) : null;
                result.Add(new InstalledWeapon(slot, weapon, enhancement?.Rule.InstalledEnhancement is null ? null : enhancement));
            }
        }

        return result;
    }

    public static InstallCandidate Candidate(EquippedWeapon weapon)
    {
        ArgumentNullException.ThrowIfNull(weapon);
        var item = weapon.Item;
        var subcategory = item.Subcategory ?? string.Empty;
        var category = EntitySlotValues.Categories.FirstOrDefault(c => subcategory.StartsWith(c, StringComparison.OrdinalIgnoreCase));
        return new InstallCandidate(
            weapon.ItemId ?? Guid.Empty,
            item.Name,
            item.Kind == ItemCategory.Weapon ? EntitySlotValues.Weapon : null,
            category,
            CombatCalculator.IsRanged(item));
    }

    private static EquippedWeapon Weapon(CharacterItem entry, IReadOnlyDictionary<Guid, ItemTemplate> templates)
    {
        var template = InventoryView.TemplateOf(templates, entry.TemplateId);
        return ItemModes.Apply(
            new EquippedWeapon(entry.Id, template?.Index, InventoryView.Resolve(templates, entry), entry.Attuned) { Rules = WeaponRules.Parse(template?.SystemJson) },
            entry.ActiveMode);
    }
}

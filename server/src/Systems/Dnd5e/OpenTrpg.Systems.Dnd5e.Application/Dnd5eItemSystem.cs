using System.Text.Json.Nodes;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Items;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Application;

public sealed class Dnd5eItemSystem(
    Dnd5eCharacterParts parts,
    ICharacterSheetService sheets,
    ICatalogRepository catalog) : IItemSystem
{
    public void ValidateTemplate(JsonObject? system, IValidationSink errors) => Dnd5eItemRules.ValidateTemplate(system, errors);

    public ItemSystemData NormalizeTemplate(JsonObject? system) => Dnd5eItemRules.NormalizeTemplate(system);

    public void ValidateOverrides(JsonObject? system, IValidationSink errors) => Dnd5eItemRules.ValidateOverrides(system, errors);

    public string? NormalizeOverrides(JsonObject? system) => Dnd5eItemRules.NormalizeOverrides(system);

    public JsonObject DescribeTemplate(ItemTemplate template) => template.Dnd5e.ToJson();

    public JsonObject DescribeSummary(ItemTemplate template) => template.Dnd5e.ToSummaryJson();

    public JsonObject DescribeEffective(ItemRef item) => item.Item.Dnd5e.ToEffectiveJson();

    public JsonObject? DescribeOverrides(string? systemJson) => systemJson is null ? null : Dnd5eItemOverrides.Parse(systemJson).ToJson();

    public bool IsEquippable(EffectiveItem item) => item.IsEquippable;

    public bool RequiresAttunement(EffectiveItem item) => item.Dnd5e.RequiresAttunement;

    public string? CatalogFilterProblem(string filter, string value) => Dnd5eItemRules.CatalogFilterProblem(filter, value);

    public string? CatalogFilterTag(string filter, string? value) => Dnd5eItemRules.CatalogFilterTag(filter, value);

    public async Task OnInventoryChangedAsync(CharacterRef character, InventoryChange change, CancellationToken cancellationToken = default) =>
        await sheets.RecalculateAsync(await parts.LoadAsync(character, cancellationToken), cancellationToken);

    public async Task<int> CarryingCapacityAsync(CharacterRef character, CancellationToken cancellationToken = default)
    {
        var sheet = await sheets.CalculateAsync(await parts.LoadAsync(character, cancellationToken), cancellationToken);
        return Dnd5eInventory.CarryingCapacity(sheet.Abilities[Abilities.Str].Score, sheet.Size);
    }

    public async Task<string?> AttunementProblemAsync(CharacterRef character, ItemTemplate template, CancellationToken cancellationToken = default)
    {
        var allowed = WeaponRules.Parse(template.SystemJson).AttunementClasses;
        if (allowed.Count == 0)
        {
            return null;
        }

        var loaded = await parts.LoadAsync(character, cancellationToken);
        if (loaded.Classes.Any(c => allowed.Contains(c.ClassIndex, StringComparer.Ordinal)))
        {
            return null;
        }

        var names = (await catalog.ListClassesByIndexAsync(allowed, cancellationToken)).ToDictionary(c => c.Index, c => c.Name, StringComparer.Ordinal);
        return string.Format(Strings.Dnd5eItemAttunementClasses, string.Join(", ", allowed.Select(i => names.GetValueOrDefault(i, i))));
    }

    public Task<string?> EquipProblemAsync(CharacterRef character, CharacterItem item, IReadOnlyDictionary<Guid, ItemTemplate> templates, CancellationToken cancellationToken = default)
    {
        if (WeaponRules.Parse(InventoryView.TemplateOf(templates, item.TemplateId)?.SystemJson).GraftSlot is not { } slot)
        {
            return Task.FromResult<string?>(null);
        }

        var other = character.Character.Items.FirstOrDefault(i => i.Id != item.Id && i.Equipped
            && string.Equals(WeaponRules.Parse(InventoryView.TemplateOf(templates, i.TemplateId)?.SystemJson).GraftSlot, slot, StringComparison.OrdinalIgnoreCase));
        return Task.FromResult(other is null
            ? null
            : string.Format(Strings.Dnd5eItemGraftSlotTaken, slot, InventoryView.Resolve(templates, other).Name));
    }
}

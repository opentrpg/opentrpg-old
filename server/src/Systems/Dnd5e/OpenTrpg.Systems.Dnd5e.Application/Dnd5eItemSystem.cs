using OpenTrpg.Core.Domain.Items;
using System.Text.Json;
using System.Text.Json.Nodes;
using FluentValidation;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Core.Domain.Rules;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Items;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Rules;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application;

public sealed class Dnd5eItemSystem(
    Dnd5eCharacterParts parts,
    ICharacterSheetService sheets,
    ICatalogRepository catalog,
    IValidator<ItemTemplateInput> templateValidator) : IItemSystem
{
    public void ValidateTemplate(JsonElement systemFields, IValidationSink errors)
    {
        ItemSystemDto? system;
        try
        {
            system = systemFields.Deserialize<ItemSystemDto>(JsonSerializerOptions.Web);
        }
        catch (JsonException)
        {
            errors.Add("system", Strings.Dnd5eItemDataInvalid);
            return;
        }

        if (system is null)
        {
            errors.Add("system", Strings.Dnd5eItemDataInvalid);
            return;
        }

        foreach (var error in templateValidator.Validate(new ItemTemplateInput { Name = "-", Category = nameof(ItemCategory.Other), System = system }).Errors)
        {
            errors.Add(error.PropertyName, error.ErrorMessage);
        }
    }

    public JsonObject DescribeEffective(ItemRef item) => Dnd5eCharacterParts.ToJsonObject(EffectiveItemSystemDto.From(item.Item));

    public async Task OnInventoryChangedAsync(CharacterRef character, InventoryChange change, CancellationToken cancellationToken = default) =>
        await sheets.RecalculateAsync(await parts.LoadAsync(character, cancellationToken), cancellationToken);

    public async Task<int> CarryingCapacityAsync(CharacterRef character, CancellationToken cancellationToken = default)
    {
        var sheet = await sheets.CalculateAsync(await parts.LoadAsync(character, cancellationToken), cancellationToken);
        return Dnd5eInventory.CarryingCapacity(sheet.Abilities[Abilities.Str].Score, sheet.Size);
    }

    public async Task<string?> AttunementProblemAsync(CharacterRef character, ItemTemplate template, CancellationToken cancellationToken = default)
    {
        var allowed = WeaponRules.Parse(template.SystemDataJson).AttunementClasses;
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
        if (WeaponRules.Parse(InventoryView.TemplateOf(templates, item.TemplateId)?.SystemDataJson).GraftSlot is not { } slot)
        {
            return Task.FromResult<string?>(null);
        }

        var other = character.Character.Items.FirstOrDefault(i => i.Id != item.Id && i.Equipped
            && string.Equals(WeaponRules.Parse(InventoryView.TemplateOf(templates, i.TemplateId)?.SystemDataJson).GraftSlot, slot, StringComparison.OrdinalIgnoreCase));
        return Task.FromResult(other is null
            ? null
            : string.Format(Strings.Dnd5eItemGraftSlotTaken, slot, InventoryView.Resolve(templates, other).Name));
    }
}

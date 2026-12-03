using System.Text.Json.Nodes;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Requirements;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Items;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application;

public sealed class Dnd5eItemSystem(
    Dnd5eCharacterParts parts,
    ICharacterSheetService sheets,
    ICatalogRepository catalog,
    IItemTemplateRepository itemTemplates,
    IDateTimeProvider clock) : IItemSystem
{
    public string FormatWeight(decimal weight) => string.Format(Strings.ItemWeightPounds, weight);

    public ItemCatalogInfo Describe() => Dnd5eItemCatalog.Describe();

    public string FallbackCategory => ItemCategory.Other.Key();

    public bool IsConsumable(EffectiveItem item) => item.IsConsumable;

    public bool IsStackable(EffectiveItem item) => item.IsStackable;

    public string? EquippableProblem(EffectiveItem item) => item.IsEquippable ? null : Strings.CharacterItemNotEquippable;

    public string? EquipSlot(EffectiveItem item) => item.EquipSlot;

    public void ValidateTemplate(JsonObject? system, IValidationSink errors) => Dnd5eItemRules.ValidateTemplate(system, errors);

    public ItemSystemData NormalizeTemplate(JsonObject? system) => Dnd5eItemRules.NormalizeTemplate(system);

    public void ValidateOverrides(JsonObject? system, IValidationSink errors) => Dnd5eItemRules.ValidateOverrides(system, errors);

    public string? NormalizeOverrides(JsonObject? system) => Dnd5eItemRules.NormalizeOverrides(system);

    public JsonObject DescribeTemplate(ItemTemplate template, ContentTexts? texts = null) => ItemTexts.Resolve(template.Dnd5e.ToJson(), template, texts);

    public JsonObject DescribeSummary(ItemTemplate template, ContentTexts? texts = null) => ItemTexts.Resolve(template.Dnd5e.ToSummaryJson(), template, texts);

    public JsonObject DescribeEffective(ItemRef item) => item.Item.Dnd5e.ToEffectiveJson();

    public JsonObject? DescribeOverrides(string? systemJson) => systemJson is null ? null : Dnd5eItemOverrides.Parse(systemJson).ToJson();

    public JsonObject DescribeEntry(CharacterItem entry, EffectiveItem item)
    {
        var json = new JsonObject { ["attuned"] = entry.Attuned };
        if (entry.InstalledIn is { } installedIn)
        {
            json[Dnd5eItemState.InstalledInKey] = installedIn;
        }

        if (ItemModes.Of(item) is { } modes)
        {
            json[Dnd5eEntryChange.ActiveModeKey] = modes.Active(entry.ActiveMode).Key;
        }

        return json;
    }

    public ElementUsesDto? EntryUses(CharacterItem entry) => UsesOf(entry);

    public static ElementUsesDto? UsesOf(CharacterItem entry) =>
        entry.Uses is { } uses && entry.ChargesMax is { } max
            ? new ElementUsesDto(entry.Charges ?? 0, max, uses.Recharge.ToString()) { RechargeText = uses.RechargeText }
            : null;

    public JsonObject DescribeInventory(CharacterRef character, int carryingCapacity) => new()
    {
        ["carryCapacity"] = carryingCapacity,
        ["attunedCount"] = Dnd5eAttunement.AttunedCount(character.Character),
    };

    public string? EntryLockProblem(CharacterItem entry, string use) =>
        entry.InstalledIn is { } installedIn ? string.Format(Strings.ItemInstalledIn, installedIn)
        : !entry.Attuned || use == ItemEntryUses.Remove ? null
        : use == ItemEntryUses.Stash ? Strings.ItemStashEndAttunement : Strings.ItemSellAttuned;

    public string? CatalogFilterTag(string filter, string value) => Dnd5eItemCatalog.FilterTag(filter, value);

    public async Task OnInventoryChangedAsync(CharacterRef character, InventoryChange change, CancellationToken cancellationToken = default)
    {
        var loaded = await parts.LoadAsync(character, cancellationToken);
        var pending = loaded.Items.Where(i => i.TemplateId is not null && (i.Uses is null || i.ActiveMode is null)).ToList();
        var templates = await InventoryView.LoadTemplatesAsync(itemTemplates, pending.Select(i => i.TemplateId), cancellationToken);
        foreach (var entry in pending)
        {
            var effective = InventoryView.Resolve(templates, entry);
            if (entry.Uses is null && effective.Uses is { } uses)
            {
                loaded.StartItemUses(entry.Id, uses, clock.UtcNow);
            }

            if (entry.ActiveMode is null && ItemModes.Of(effective) is { } modes)
            {
                loaded.Character.SetItemSystemState(entry.Id, entry.WithActiveMode(modes.Active(null).Key), clock.UtcNow);
            }
        }

        await sheets.RecalculateAsync(loaded, cancellationToken);
    }

    public async Task<int> CarryingCapacityAsync(CharacterRef character, CancellationToken cancellationToken = default)
    {
        var sheet = await sheets.CalculateAsync(await parts.LoadAsync(character, cancellationToken), cancellationToken);
        return Dnd5eInventory.CarryingCapacity(sheet.Abilities[Abilities.Str].Score, sheet.Size);
    }

    public void ValidateEntrySystem(JsonObject system, IValidationSink errors) => Dnd5eEntryChange.Read(system, errors);

    public async Task ApplyEntrySystemAsync(
        CharacterRef character,
        CharacterItem entry,
        JsonObject system,
        IReadOnlyDictionary<Guid, ItemTemplate> templates,
        DateTimeOffset now,
        CancellationToken cancellationToken = default)
    {
        var change = Dnd5eEntryChange.ReadChecked(system);
        if (change.ActiveMode is { } mode)
        {
            var modes = ItemModes.Of(InventoryView.Resolve(templates, entry));
            if (modes is null || !modes.Has(mode))
            {
                throw AppException.Validation("system." + Dnd5eEntryChange.ActiveModeKey, modes is null
                    ? Strings.Dnd5eEntryActiveModeNone
                    : string.Format(Strings.Dnd5eEntryActiveModeUnknown, mode, string.Join(", ", modes.Modes.Select(m => m.Key))));
            }

            character.Character.SetItemSystemState(entry.Id, entry.WithActiveMode(mode), now);
        }

        if (!change.ChangesAttunement)
        {
            return;
        }

        if (change.Attuned == true && !entry.Attuned && InventoryView.TemplateOf(templates, entry.TemplateId) is { } template
            && await AttunementProblemAsync(character, template, cancellationToken) is { } problem)
        {
            throw DomainException.RuleViolation(problem);
        }

        Dnd5eAttunement.Change(character.Character, entry.Id, change.Attuned, change.ReplaceAttunedItemId, i => InventoryView.Resolve(templates, i), now);
    }

    private async Task<string?> AttunementProblemAsync(CharacterRef character, ItemTemplate template, CancellationToken cancellationToken)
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
        if (item.InstalledIn is { } installedIn)
        {
            return Task.FromResult<string?>(string.Format(Strings.ItemInstalledIn, installedIn));
        }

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

using OpenTrpg.Core.Application.Items;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public static class CombatSummaryBuilder
{
    public static CombatSummaryDto Build(
        Dnd5eCharacter character,
        CharacterSheet sheet,
        SheetCatalog catalog,
        IReadOnlyDictionary<Guid, ItemTemplate> templates,
        IReadOnlyList<CharacterResourceDto> resources,
        PanelListData lists)
    {
        var enhancementsOf = catalog.Enhancements(character);
        var items = character.Items
            .Select(i => (Entry: i, Template: InventoryView.TemplateOf(templates, i.TemplateId), Enhanced: Dnd5eInventory.Enhance(i, templates, enhancementsOf)))
            .Select(i => (i.Entry, i.Template, i.Enhanced, Effective: i.Enhanced.Item))
            .OrderBy(i => i.Entry.SortOrder)
            .ThenBy(i => i.Effective.Name, StringComparer.InvariantCultureIgnoreCase)
            .ThenBy(i => i.Entry.Id)
            .ToList();
        var equipped = items.Where(i => i.Entry.Equipped).ToList();
        var texts = catalog.Texts;
        var sources = items.Where(i => i.Template is not null).ToDictionary(i => i.Entry.Id, i => i.Template!);
        AttackModeDto Mode(Guid? itemId, ItemModeRef mode)
        {
            var name = ItemTexts.Mode(texts, itemId is { } id ? sources.GetValueOrDefault(id)?.Source : null, mode.Localized, mode.Name);
            return new AttackModeDto(mode.Key, name.Name) { OriginalName = name.OriginalName };
        }

        string? SwitchText(Guid? itemId, string? text) =>
            text is null || itemId is not { } id || sources.GetValueOrDefault(id) is not { } template
                ? text
                : texts.For(template.Source, template.LocalizedJson).Text(ItemModeSet.SwitchTextKey, text);

        var attacks = CombatCalculator.Attacks(
                character,
                sheet,
                equipped.Select(i => ItemModes.Apply(
                    new EquippedWeapon(i.Entry.Id, i.Template?.Index, i.Effective, i.Entry.Attuned)
                    {
                        Rules = WeaponRules.Parse(i.Template?.SystemJson),
                        EnhancementBonuses = i.Enhanced.Bonuses,
                    },
                    i.Entry.ActiveMode)),
                PanelResolver.StateModifiers(character, sheet, catalog))
            .Select(a =>
            {
                var name = a.Natural ? texts.Name(null, a.Localized, a.Name) : new ResolvedName(a.Name, null);
                return new AttackDto(
                    a.ItemId, name.Name, a.AttackBonus, a.Damage, a.DamageType, a.VersatileDamage, a.Range, a.Properties, a.Notes,
                    ValueBreakdownDto.From(a.AttackBreakdown), ValueBreakdownDto.From(a.DamageBreakdown))
                {
                    OriginalName = name.OriginalName,
                    CriticalRange = a.CriticalRange,
                    CriticalRangeSource = a.CriticalRangeSource,
                    Warnings = a.Warnings,
                    Natural = a.Natural,
                    PowerAttack = a.PowerAttack is { } power ? new PowerAttackDto(power.AttackPenalty, power.DamageBonus, power.Source) : null,
                    Mode = a.Modes is { } modes ? Mode(a.ItemId, modes.Active) : null,
                    Modes = a.Modes?.Modes.Select(m => Mode(a.ItemId, m)).ToList() ?? [],
                    SwitchCost = a.Modes?.SwitchCost.ToString(),
                    SwitchText = SwitchText(a.ItemId, a.Modes?.SwitchText),
                };
            })
            .ToList();

        var spellSlots = Enumerable.Range(1, 9)
            .Select(level => new SpellSlotDto(level, sheet.SpellSlotMax(level), character.SpellSlotsUsed(level)))
            .Where(s => s.Max > 0 || s.Used > 0)
            .ToList();
        var pactSlots = sheet.PactMagic is { } pact
            ? new SpellSlotDto(pact.SlotLevel, pact.Slots, character.SpellSlotsUsed(SpellSlotState.PactLevel))
            : null;

        var quickConsumables = items
            .Select(i => (i.Entry, i.Effective, Uses: Dnd5eItemSystem.UsesOf(i.Entry)))
            .Where(i => i.Effective.IsConsumable || i.Uses is not null)
            .Select(i => new QuickConsumableDto(i.Entry.Id, i.Effective.Name, i.Entry.Quantity, i.Entry.Charges) { Uses = i.Uses })
            .ToList();

        var onceSinceLongRest = character.Resources
            .Where(r => r.Recharge == RechargeKind.LongRest && r.Max == 1)
            .OrderBy(r => r.IsAuto ? 0 : 1)
            .ThenBy(r => r.Name, StringComparer.Ordinal)
            .Select(r => new OnceSinceLongRestDto(r.Key, resources.FirstOrDefault(d => d.Id == r.Id)?.Name ?? r.Name, r.Used >= r.Max))
            .ToList();

        return new CombatSummaryDto(attacks, spellSlots, pactSlots, resources, quickConsumables, onceSinceLongRest)
        {
            Panels = PanelResolver.Resolve(character, sheet, catalog, resources, lists),
            Counters = [.. sheet.Counters.Select(c => CounterDto.From(c, catalog.Texts))],
            CounterActions = CounterActionDto.ListFrom(character, sheet, resources, catalog.Texts),
        };
    }
}

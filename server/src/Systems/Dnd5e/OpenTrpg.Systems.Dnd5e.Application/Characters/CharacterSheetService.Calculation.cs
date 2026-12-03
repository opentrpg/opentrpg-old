using OpenTrpg.Core.Application.Requirements;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Files;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Core.Application.Party;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Items;
using OpenTrpg.Systems.Dnd5e.Application.Party;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed partial class CharacterSheetService
{
    private async Task<CharacterSheet> CalculateAsync(Dnd5eCharacter character, SheetCatalog sheetCatalog, CancellationToken cancellationToken)
    {
        var equipped = character.Items.Where(i => i.Equipped).ToList();
        var templates = await InventoryView.LoadTemplatesAsync(itemTemplates, equipped.Select(i => i.TemplateId), cancellationToken);
        return SheetCalculator.Calculate(sheetCatalog.InputFor(character, Dnd5eInventory.Gear(equipped, templates, sheetCatalog.Enhancements(character))));
    }

    private async Task<IReadOnlyDictionary<Guid, CharacterSheet>> CalculateManyAsync(
        IReadOnlyList<Dnd5eCharacter> characters,
        SheetCatalog sheetCatalog,
        CancellationToken cancellationToken)
    {
        var templates = await InventoryView.LoadTemplatesAsync(
            itemTemplates,
            characters.SelectMany(c => c.Items).Where(i => i.Equipped).Select(i => i.TemplateId),
            cancellationToken);
        return characters.ToDictionary(
            c => c.Id,
            c => SheetCalculator.Calculate(sheetCatalog.InputFor(c, Dnd5eInventory.Gear(c.Items.Where(i => i.Equipped), templates, sheetCatalog.Enhancements(c)))));
    }

    private static List<SpellSlotDto> SpellSlots(Dnd5eCharacter character, CharacterSheet sheet) =>
        Enumerable.Range(SpellSlotState.PactLevel, 10)
            .Select(level => new SpellSlotDto(level, sheet.SpellSlotMax(level), character.SpellSlotsUsed(level)))
            .Where(s => s.Max > 0 || s.Used > 0)
            .ToList();

    internal static List<ResourceTemplate> AutoResourceTemplates(Dnd5eCharacter character, CharacterSheet sheet) =>
        [.. ResourceTemplate.WithBonuses([.. ClassResourceRules.ForClasses(character.Classes, sheet.AbilityModifiers), .. sheet.ChoiceResources], sheet.FeatureModifiers)];

    private static CharacterSheetDto ToDto(CharacterSheet sheet) => new(
        sheet.Abilities.ToDictionary(a => a.Key, a => new AbilityDto(a.Value.Score, a.Value.Modifier, a.Value.Overridden)),
        sheet.TotalLevel,
        sheet.ProficiencyBonus,
        sheet.SavingThrows.ToDictionary(s => s.Key, s => new SavingThrowDto(s.Value.Value, s.Value.Proficient, s.Value.Overridden)),
        sheet.Skills.Select(s => new SheetSkillDto(s.Index, s.Name, s.Ability, s.Value, s.Proficient, s.Expertise, s.Overridden)).ToList(),
        sheet.PassivePerception,
        sheet.Initiative,
        sheet.ArmorClass,
        sheet.Speed,
        sheet.HitPointsMax,
        sheet.HitDice.Select(h => new HitDiceDto(h.ClassIndex, h.Die, h.Total, h.Remaining)).ToList(),
        sheet.Spellcasting.Select(s => new SpellcastingDto(s.ClassIndex, s.Ability, s.SaveDc, s.AttackBonus, s.PreparedMax)
        {
            Name = s.Name,
            AbilityOverridden = s.AbilityOverridden,
            SpellsKnownMax = s.SpellsKnownMax,
            CantripsKnownMax = s.CantripsKnownMax,
            MaxSpellLevel = s.MaxSpellLevel,
            Progression = s.Progression,
            HitPointCost = s.HitPointCost,
            UsesResource = s.UsesResource,
            CantripSaveDc = s.CantripSaveDc,
            CantripAttackBonus = s.CantripAttackBonus,
            CriticalRange = s.CriticalRange,
            CriticalRangeSource = s.CriticalRangeSource,
        }).ToList(),
        sheet.PactMagic?.SlotLevel,
        sheet.OverriddenFields,
        sheet.ItemEffects.Select(e => new ItemEffectDto(e.ItemName, e.Kind.ToString(), e.Target, e.Value)).ToList(),
        sheet.Breakdowns.ToDictionary(b => b.Key, b => ValueBreakdownDto.From(b.Value), StringComparer.Ordinal))
    {
        Resistances = sheet.Resistances.Select(r => new ResistanceDto(r.DamageType, r.Source, r.Label)).ToList(),
        BreathWeapon = sheet.BreathWeapon is { } b ? new BreathWeaponValueDto(b.Name, b.Source, b.DamageType, b.Dice, b.SaveAbility, b.Area, b.Dc) : null,
        Immunities = sheet.Immunities.Select(Defense).ToList(),
        ConditionImmunities = sheet.ConditionImmunities.Select(Defense).ToList(),
        LostSavingThrows = sheet.LostSavingThrows.Select(Defense).ToList(),
        LostSkills = sheet.LostSkills.Select(Defense).ToList(),
        ClassSaveDcs = sheet.ClassSaveDcs.Select(d => new ClassSaveDcDto(d.ClassIndex, d.Name, d.Ability, d.Dc, d.BreakdownKey)).ToList(),
        PassiveInvestigation = sheet.PassiveInvestigation,
        PassiveInsight = sheet.PassiveInsight,
        AbilityMaxScores = sheet.AbilityMaxScores,
        Size = sheet.Size,
        SizeSource = sheet.SizeSource,
        Speeds = sheet.Speeds.ToDictionary(v => v.Mode, v => v.Feet, StringComparer.Ordinal),
        DeathSaveFailuresToDie = sheet.DeathSaveFailuresToDie,
        DeathSaveFailuresSource = sheet.DeathSaveFailuresSource,
        RecoversAllHitDice = sheet.RecoversAllHitDice,
        HitDiceRecoverySource = sheet.HitDiceRecoverySource,
    };

    private static DefenseDto Defense(SourcedValue value) => new(value.Value, value.Source, value.Label);
}

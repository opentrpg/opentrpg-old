using OpenTrpg.Core.Application.Requirements;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed partial class LevelUpPlanner
{
    private static EffectPreviewDto PreviewOf(ChoiceModifier modifier, CharacterSheet sheet)
    {
        var target = modifier.Target;
        (string? Field, string Label, int? Before) affected = modifier.Kind switch
        {
            ItemModifierKind.ArmorClassBonus => ("armorClass", Strings.CharPreviewArmorClass, sheet.ArmorClass),
            ItemModifierKind.InitiativeBonus => ("initiative", Strings.CharPreviewInitiative, sheet.Initiative),
            ItemModifierKind.SpeedBonus => ("speed", Strings.CharPreviewSpeed, sheet.Speed),
            ItemModifierKind.HitPointsMaxBonus => ("hitPointsMax", Strings.CharPreviewHitPointsMax, sheet.HitPointsMax),
            ItemModifierKind.AbilityBonus when target is not null && sheet.Abilities.TryGetValue(target, out var ability) =>
                ($"ability.{target}", BreakdownLabels.Ability(target), ability.Score),
            ItemModifierKind.SaveBonus when target is not null && sheet.SavingThrows.TryGetValue(target, out var save) =>
                ($"save.{target}", string.Format(Strings.CharPreviewSave, BreakdownLabels.Ability(target)), save.Value),
            ItemModifierKind.SaveBonus => (null, Strings.CharPreviewSaves, null),
            ItemModifierKind.SkillBonus when target is not null && sheet.Skills.FirstOrDefault(s => s.Index == target) is { } skill =>
                ($"skill.{target}", skill.Name, skill.Value),
            ItemModifierKind.SkillBonus => (null, Strings.CharPreviewSkills, null),
            ItemModifierKind.AttackBonus => ("attacks", Strings.CharPreviewAttack, null),
            ItemModifierKind.DamageBonus => ("attacks", Strings.CharPreviewDamage, null),
            ItemModifierKind.PassiveBonus when target == ModifierTargets.Perception => ("passivePerception", Strings.CharPreviewPassivePerception, sheet.PassivePerception),
            ItemModifierKind.PassiveBonus when target == ModifierTargets.Investigation => (SheetCalculator.PassiveInvestigationKey, Strings.CharPreviewPassiveInvestigation, sheet.PassiveInvestigation),
            ItemModifierKind.PassiveBonus => (SheetCalculator.PassiveInsightKey, Strings.CharPreviewPassiveInsight, sheet.PassiveInsight),
            ItemModifierKind.SpellSaveDcBonus => (null, Strings.CharPreviewSpellSaveDc, null),
            ItemModifierKind.SpellAttackBonus => (null, Strings.CharPreviewSpellAttack, null),
            ItemModifierKind.ArmorClassFormula => ("armorClass", Strings.CharPreviewArmorClassFormula, null),
            ItemModifierKind.CriticalRange => (null, Strings.CharPreviewCriticalRange, null),
            ItemModifierKind.AbilityMax when target is not null => ($"ability.{target}", string.Format(Strings.CharPreviewAbilityMax, BreakdownLabels.Ability(target)), null),
            ItemModifierKind.Speed when target is not null => (SheetCalculator.SpeedKey(target), string.Format(Strings.CharPreviewSpeedOf, ModifierTargets.SpeedLabel(target)), null),
            ItemModifierKind.DeathSaveFailures => (null, Strings.CharPreviewDeathSaveFailures, null),
            ItemModifierKind.HitDiceRecovery => (null, Strings.CharPreviewHitDiceRecovery, null),
            ItemModifierKind.ResourceMaxBonus => (null, string.Format(Strings.CharPreviewResourceMax, target), null),
            ItemModifierKind.PowerAttack => ("attacks", target == ModifierTargets.Ranged
                ? Strings.CharPreviewPowerAttackRanged
                : Strings.CharPreviewPowerAttackHeavy, null),
            ItemModifierKind.MartialArts => ("attacks", Strings.CharPreviewMartialArts, null),
            ItemModifierKind.SpellSaveAutoFail => (null, Strings.CharPreviewSpellSaveAutoFail, null),
            ItemModifierKind.DamageResistance => (null, string.Format(Strings.CharPreviewDamageResistance, target), null),
            ItemModifierKind.Sense when target is not null => (SheetCalculator.SenseKey(target), string.Format(Strings.CharPreviewSense, target), null),
            ItemModifierKind.AttacksPerAction => ("attacksPerAction", Strings.CharPreviewAttacksPerAction, sheet.AttacksPerAction),
            _ => (null, modifier.Kind.ToString(), null),
        };

        var value = modifier.ValueTable is { } table
            ? table.At(SheetVariables.OfSheet(sheet), ScaleVariables.ClassLevel)?.Value ?? 0
            : modifier.Formula is { } formula
            ? ModifierFormulas.Parts(formula, modifier.Kind, string.Empty, SheetVariables.OfSheet(sheet) with { WalkingSpeed = sheet.Speed })?.Sum(p => p.Value) ?? 0
            : modifier.Value;
        var additive = modifier.Kind is not (ItemModifierKind.ArmorClassFormula or ItemModifierKind.CriticalRange or ItemModifierKind.AbilityMax
            or ItemModifierKind.Speed or ItemModifierKind.DeathSaveFailures or ItemModifierKind.HitDiceRecovery
            or ItemModifierKind.PowerAttack or ItemModifierKind.MartialArts or ItemModifierKind.SpellSaveAutoFail
            or ItemModifierKind.DamageResistance or ItemModifierKind.Sense or ItemModifierKind.AttacksPerAction);
        var holds = ConditionEvaluator.Holds(modifier.Condition, sheet.Conditions);
        return new EffectPreviewDto(
            BreakdownSources.Feature,
            affected.Label,
            value,
            affected.Field,
            additive ? affected.Before : null,
            additive && affected.Before is { } before ? before + (holds ? value : 0) : null,
            ConditionText.Describe(modifier.Condition));
    }
}

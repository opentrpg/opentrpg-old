using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private bool CharacterRuleModifier(string path, ItemModifierKind kind, string? rawTarget, int? value, out string? target)
    {
        target = string.IsNullOrWhiteSpace(rawTarget) ? null : rawTarget.Trim().ToLowerInvariant();
        string? error = kind switch
        {
            ItemModifierKind.ArmorClassFormula => target is not null ? Strings.PackModifierNoTarget
                : value is < 0 or > 30 ? Strings.PackArmorClassBaseRange : null,
            ItemModifierKind.CriticalRange => target is not null && !ModifierTargets.CriticalRange.Contains(target, StringComparer.Ordinal)
                ? Strings.PackTargetWeaponOrSpell
                : value is < 2 or > 19 ? Strings.PackCriticalRange : null,
            ItemModifierKind.SpellSaveDcBonus or ItemModifierKind.SpellAttackBonus =>
                target is not null && (target.Length > IndexMaxLength || !IndexPattern().IsMatch(target))
                    ? Strings.PackTargetClassOrNone
                    : value is < Dnd5eItemLimits.MinModifier or > Dnd5eItemLimits.MaxModifier ? string.Format(Strings.PackValueRange, Dnd5eItemLimits.MinModifier, Dnd5eItemLimits.MaxModifier) : null,
            ItemModifierKind.PassiveBonus => target is null || !ModifierTargets.Passives.Contains(target, StringComparer.Ordinal)
                ? string.Format(Strings.PackTargetMustBe, string.Join(", ", ModifierTargets.Passives))
                : value is < Dnd5eItemLimits.MinModifier or > Dnd5eItemLimits.MaxModifier ? string.Format(Strings.PackValueRange, Dnd5eItemLimits.MinModifier, Dnd5eItemLimits.MaxModifier) : null,
            ItemModifierKind.AbilityMax => target is null || !Abilities.IsValid(target)
                ? Strings.PackModifierNeedsAbility
                : value is < 1 or > 30 ? Strings.PackMaximumRange : null,
            ItemModifierKind.Speed => target is null || !ModifierTargets.Speeds.Contains(target, StringComparer.Ordinal)
                ? string.Format(Strings.PackTargetMustBe, string.Join(", ", ModifierTargets.Speeds))
                : value is < 0 or > 200 ? Strings.PackSpeedRange : null,
            ItemModifierKind.DeathSaveFailures => target is not null ? Strings.PackModifierNoTarget
                : value is < 3 or > 10 ? Strings.PackDeathSaveFailuresRange : null,
            ItemModifierKind.HitDiceRecovery => target != ModifierTargets.All ? Strings.PackTargetAllHitDice : null,
            ItemModifierKind.ResourceMaxBonus => target is null || target.Length > IndexMaxLength || !IndexPattern().IsMatch(target)
                ? Strings.PackTargetResourceKey
                : value is < Dnd5eItemLimits.MinModifier or > Dnd5eItemLimits.MaxModifier ? string.Format(Strings.PackValueRange, Dnd5eItemLimits.MinModifier, Dnd5eItemLimits.MaxModifier) : null,
            ItemModifierKind.PowerAttack => target is null || !ModifierTargets.PowerAttack.Contains(target, StringComparer.Ordinal)
                ? Strings.PackTargetHeavyOrRanged
                : value is < 1 or > 10 ? Strings.PackAttackPenaltyRange : null,
            ItemModifierKind.MartialArts => target is not null ? Strings.PackModifierNoTarget
                : value is not null ? Strings.PackModifierNoValue : null,
            ItemModifierKind.SpellSaveAutoFail => target is not null ? Strings.PackModifierNoTarget
                : value is < 1 or > SheetCalculator.MaxSaveAutoFail ? string.Format(Strings.PackSaveAutoFailRange, SheetCalculator.MaxSaveAutoFail) : null,
            ItemModifierKind.DamageResistance => target is null || !KnownDamageType(target)
                ? string.Format(Strings.PackDamageTypeUnknown, string.Join(", ", DamageTypeIndexes))
                : value is not null ? Strings.PackModifierNoValue : null,
            ItemModifierKind.Sense => target is null || !ModifierTargets.Senses.Contains(target, StringComparer.Ordinal)
                ? string.Format(Strings.PackTargetMustBe, string.Join(", ", ModifierTargets.Senses))
                : value is < 1 or > ModifierTargets.MaxSenseFeet ? string.Format(Strings.PackValueRange, 1, ModifierTargets.MaxSenseFeet) : null,
            ItemModifierKind.AttacksPerAction => target is not null ? Strings.PackModifierNoTarget
                : value is < 1 or > ModifierTargets.MaxAttacksPerAction ? string.Format(Strings.PackValueRange, 1, ModifierTargets.MaxAttacksPerAction) : null,
            _ => Strings.PackModifierKindInvalid,
        };

        if (error is not null)
        {
            AddError(path, error);
            return false;
        }

        return true;
    }

    private static ConditionUse? ConditionUseOf(ItemModifierKind kind, string? target) => kind switch
    {
        ItemModifierKind.AbilityBonus or ItemModifierKind.AbilitySet or ItemModifierKind.AbilityMax or ItemModifierKind.ResourceMaxBonus
            or ItemModifierKind.DeathSaveFailures or ItemModifierKind.HitDiceRecovery or ItemModifierKind.SpellSaveAutoFail => null,
        ItemModifierKind.AttackBonus or ItemModifierKind.DamageBonus or ItemModifierKind.PowerAttack => ConditionUse.Attack,
        ItemModifierKind.CriticalRange when target != ModifierTargets.Spell => ConditionUse.Attack,
        ItemModifierKind.SpellSaveDcBonus or ItemModifierKind.SpellAttackBonus => ConditionUse.Spell,
        _ => ConditionUse.Sheet,
    };

    private List<string> ArmorClassAbilities(string path, List<string?>? values)
    {
        var abilities = new List<string>();
        ForEachText(path, values, (abilityPath, ability) =>
        {
            var key = ability.ToLowerInvariant();
            if (!Abilities.IsValid(key))
            {
                AddError(abilityPath, Strings.PackAbilityUnknownHint);
            }
            else if (!abilities.Contains(key))
            {
                abilities.Add(key);
            }
        });

        if (abilities.Count > 3)
        {
            AddError(path, Strings.PackMaxThreeAbilities);
        }

        return abilities;
    }

    private string? AbilityIncreaseOf(string path, PackAbilityIncreaseJson? increase)
    {
        if (increase is null)
        {
            return null;
        }

        var amount = RequiredInt($"{path}.amount", increase.Amount, 1, 2);
        var from = new List<string>();
        ForEachText($"{path}.from", increase.From, (abilityPath, ability) =>
        {
            var key = ability.ToLowerInvariant();
            if (!Abilities.IsValid(key))
            {
                AddError(abilityPath, Strings.PackAbilityUnknownHint);
            }
            else if (!from.Contains(key))
            {
                from.Add(key);
            }
        });

        return amount is null ? null : LevelChoiceJson.Serialize(new { amount, from });
    }
}

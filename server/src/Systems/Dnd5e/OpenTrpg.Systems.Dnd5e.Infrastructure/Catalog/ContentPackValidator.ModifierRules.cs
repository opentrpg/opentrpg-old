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
            _ => Strings.PackModifierKindInvalid,
        };

        if (error is not null)
        {
            AddError(path, error);
            return false;
        }

        return true;
    }

    private static IReadOnlyList<string>? ConditionsOf(ItemModifierKind kind, string? target) => kind switch
    {
        ItemModifierKind.ArmorClassFormula => [ModifierConditions.NoArmor, ModifierConditions.NoArmorNoShield],
        ItemModifierKind.CriticalRange when target == ModifierTargets.Spell => [],
        ItemModifierKind.CriticalRange =>
        [
            ModifierConditions.RangedWeapon, ModifierConditions.Firearm, ModifierConditions.OneHandedMeleeNoOtherWeapon,
            ModifierConditions.TwoHandedMelee,
        ],
        ItemModifierKind.SpellSaveDcBonus or ItemModifierKind.SpellAttackBonus => [ModifierConditions.Cantrip],
        ItemModifierKind.PassiveBonus or ItemModifierKind.AbilityMax or ItemModifierKind.Speed
            or ItemModifierKind.DeathSaveFailures or ItemModifierKind.HitDiceRecovery or ItemModifierKind.ResourceMaxBonus
            or ItemModifierKind.PowerAttack or ItemModifierKind.MartialArts => [],
        _ => ModifierConditions.All.Where(c => c != ModifierConditions.Cantrip).ToList(),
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

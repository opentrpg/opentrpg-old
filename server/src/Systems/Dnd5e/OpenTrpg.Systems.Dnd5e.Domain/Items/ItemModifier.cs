using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Items;

public enum ItemModifierKind
{
    AbilityBonus,

    AbilitySet,

    SaveBonus,

    SkillBonus,

    ArmorClassBonus,

    AttackBonus,

    DamageBonus,

    SpeedBonus,

    HitPointsMaxBonus,

    InitiativeBonus,

    ArmorClassFormula,

    CriticalRange,

    SpellSaveDcBonus,

    SpellAttackBonus,

    PassiveBonus,

    AbilityMax,

    Speed,

    DeathSaveFailures,

    HitDiceRecovery,

    ResourceMaxBonus,

    PowerAttack,

    MartialArts,

    SpellSaveAutoFail,

    DamageResistance,

    Sense,

    AttacksPerAction,
}

public sealed record ItemModifier(ItemModifierKind Kind, string? Target, int Value)
{
    public string? Validate()
    {
        if (!Enum.IsDefined(Kind))
        {
            return Strings.ItemModifierTypeInvalid;
        }

        if (!IsItemKind(Kind))
        {
            return Strings.ItemModifierTypeNotForItems;
        }

        var target = NormalizeTarget(Target);
        switch (Kind)
        {
            case ItemModifierKind.AbilityBonus or ItemModifierKind.AbilitySet:
                if (target is null || !Abilities.IsValid(target))
                {
                    return Strings.ItemModifierNeedsAbility;
                }

                break;
            case ItemModifierKind.SaveBonus:
                if (target is not null && !Abilities.IsValid(target))
                {
                    return Strings.ItemModifierSaveInvalid;
                }

                break;
            case ItemModifierKind.SkillBonus:
                if (target is { Length: > Dnd5eItemLimits.ModifierTargetMaxLength })
                {
                    return string.Format(Strings.ItemModifierSkillTooLong, Dnd5eItemLimits.ModifierTargetMaxLength);
                }

                break;
            default:
                if (target is not null)
                {
                    return Strings.ItemModifierNoTarget;
                }

                break;
        }

        var (min, max) = Kind == ItemModifierKind.AbilitySet
            ? (Dnd5eItemLimits.MinAbilitySet, Dnd5eItemLimits.MaxModifier)
            : (Dnd5eItemLimits.MinModifier, Dnd5eItemLimits.MaxModifier);
        return Value < min || Value > max ? string.Format(Strings.ItemModifierValueRange, min, max) : null;
    }

    public ItemModifier Normalize()
    {
        if (Validate() is { } error)
        {
            throw DomainException.RuleViolation(error);
        }

        return this with { Target = NormalizeTarget(Target) };
    }

    public static IReadOnlyList<ItemModifier>? NormalizeAll(IReadOnlyList<ItemModifier>? modifiers)
    {
        if (modifiers is null)
        {
            return null;
        }

        if (modifiers.Count > Dnd5eItemLimits.MaxModifiers)
        {
            throw DomainException.RuleViolation(TooManyMessage);
        }

        return modifiers.Select(m => m.Normalize()).ToArray();
    }

    public static bool IsItemKind(ItemModifierKind kind) => kind < ItemModifierKind.ArmorClassFormula;

    public static string TooManyMessage => string.Format(Strings.ItemModifiersTooMany, Dnd5eItemLimits.MaxModifiers);

    private static string? NormalizeTarget(string? target) =>
        string.IsNullOrWhiteSpace(target) ? null : target.Trim().ToLowerInvariant();
}

using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Items;

public sealed partial record Dnd5eItemOverrides
{
    public Dnd5eItemOverrides Normalize()
    {
        var damageDice = NormalizedText(DamageDice, Dnd5eItemLimits.DiceMaxLength, Strings.LabelDamageDice);
        var damageType = NormalizedText(DamageType, Dnd5eItemLimits.DamageTypeMaxLength, Strings.LabelDamageType);
        var versatileDice = NormalizedText(VersatileDice, Dnd5eItemLimits.DiceMaxLength, Strings.LabelVersatileDice);
        if (Rarity is { } rarity && !Enum.IsDefined(rarity))
        {
            throw DomainException.RuleViolation(Strings.ItemRarityInvalid);
        }

        CheckRange(RangeNormal, 0, Dnd5eItemLimits.MaxRange, Strings.LabelRangeNormal);
        CheckRange(RangeLong, 0, Dnd5eItemLimits.MaxRange, Strings.LabelRangeLong);
        CheckRange(ArmorClassBase, 0, Dnd5eItemLimits.MaxArmorClass, Strings.LabelArmorClassBase);
        CheckRange(MaxDexBonus, 0, Dnd5eItemLimits.MaxDexBonus, Strings.LabelMaxDexBonus);
        CheckRange(StrengthMinimum, 0, Dnd5eItemLimits.MaxStrengthMinimum, Strings.LabelStrengthMinimum);
        CheckRange(AttackBonus, Dnd5eItemLimits.MinBonus, Dnd5eItemLimits.MaxBonus, Strings.LabelAttackBonus);
        CheckRange(DamageBonus, Dnd5eItemLimits.MinBonus, Dnd5eItemLimits.MaxBonus, Strings.LabelDamageBonus);
        var modifiers = ItemModifier.NormalizeAll(Modifiers);

        return this with
        {
            DamageDice = damageDice,
            DamageType = damageType,
            VersatileDice = versatileDice,
            Properties = NormalizedList(Properties, Dnd5eItemLimits.PropertyMaxLength, Strings.LabelProperties),
            Effects = NormalizedList(Effects, Dnd5eItemLimits.EffectMaxLength, Strings.LabelEffects),
            Modifiers = modifiers,
        };
    }

    private static string? NormalizedText(string? value, int maxLength, string label)
    {
        var trimmed = value?.Trim();
        if (trimmed is { Length: > 0 } && trimmed.Length > maxLength)
        {
            throw DomainException.RuleViolation(string.Format(Strings.LabelTextTooLong, label, maxLength));
        }

        return string.IsNullOrEmpty(trimmed) ? null : trimmed;
    }

    private static IReadOnlyList<string>? NormalizedList(IReadOnlyList<string>? values, int entryMaxLength, string label)
    {
        if (values is null)
        {
            return null;
        }

        var result = values.Select(v => v?.Trim()).Where(v => !string.IsNullOrEmpty(v)).Cast<string>().ToArray();
        if (result.Length > Dnd5eItemLimits.MaxListEntries || result.Any(v => v.Length > entryMaxLength))
        {
            throw DomainException.RuleViolation(
                string.Format(Strings.LabelListTooLong, label, Dnd5eItemLimits.MaxListEntries, entryMaxLength));
        }

        return result.Length == 0 ? null : result;
    }

    private static void CheckRange(int? value, int min, int max, string label)
    {
        if (value is { } v && (v < min || v > max))
        {
            throw DomainException.RuleViolation(string.Format(Strings.LabelRange, label, min, max));
        }
    }
}

using OpenTrpg.Core.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Domain.Items;

public static class Dnd5eItemLimits
{
    public const int DiceMaxLength = 32;
    public const int DamageTypeMaxLength = 32;
    public const int MaxListEntries = ItemLimits.MaxListEntries;
    public const int PropertyMaxLength = 100;
    public const int EffectMaxLength = 500;
    public const int MaxRange = 10_000;
    public const int MaxArmorClass = 30;
    public const int MaxDexBonus = 10;
    public const int MaxStrengthMinimum = 30;
    public const int MinBonus = -20;
    public const int MaxBonus = 20;

    public const int MinModifier = -10;

    public const int MaxModifier = 30;

    public const int MinAbilitySet = 1;

    public const int MaxModifiers = 10;

    public const int ModifierTargetMaxLength = 64;
}

using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public static partial class CombatCalculator
{
    private static List<BreakdownPart> FeatureParts(IEnumerable<FeatureModifier> modifiers, ConditionContext context) =>
        modifiers
            .Where(m => ConditionEvaluator.Holds(m.Condition, context))
            .SelectMany(m => m.ValueParts)
            .ToList();

    private static ConditionAttackFacts WeaponFacts(EffectiveItem item, bool ranged, string ability, bool otherWeapon) =>
        new(ranged ? AttackRange.Ranged : AttackRange.Melee, AttackWith.Weapon)
        {
            Properties = item.Dnd5e.Properties.Select(Slug).ToHashSet(StringComparer.Ordinal),
            Category = ConditionAttackFacts.CategoryOf(item.Subcategory),
            Grip = HasProperty(item, TwoHanded) ? WeaponGrip.TwoHanded : WeaponGrip.OneHanded,
            OtherWeapon = otherWeapon,
            Ability = ability,
        };

    private static ConditionAttackFacts NaturalFacts(NaturalWeapon weapon, string ability, bool otherWeapon)
    {
        var properties = new HashSet<string>(StringComparer.Ordinal);
        if (weapon.Finesse)
        {
            properties.Add(Finesse);
        }

        if (weapon.Reach > 5)
        {
            properties.Add(Reach);
        }

        return new ConditionAttackFacts(AttackRange.Melee, AttackWith.Natural) { Properties = properties, OtherWeapon = otherWeapon, Ability = ability };
    }
}

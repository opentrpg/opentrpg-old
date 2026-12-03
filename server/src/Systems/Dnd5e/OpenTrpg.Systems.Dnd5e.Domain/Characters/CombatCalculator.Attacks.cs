using System.Globalization;
using System.Text;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public static partial class CombatCalculator
{
    private sealed partial class AttackRun
    {
        private readonly Dnd5eCharacter _character;
        private readonly CharacterSheet _sheet;
        private readonly int _str;
        private readonly int _dex;
        private readonly int? _martialArtsDie;
        private readonly MartialArtsRule? _martialArts;
        private readonly HashSet<string> _weaponKeys;
        private readonly List<BreakdownPart> _globalAttack;
        private readonly List<BreakdownPart> _globalDamage;
        private readonly List<FeatureModifier> _featureAttack;
        private readonly List<FeatureModifier> _featureDamage;
        private readonly List<EquippedWeapon> _equippedWeapons;
        private readonly List<FeatureModifier> _powerAttacks;
        private readonly List<FeatureModifier> _criticals;
        private readonly ConditionContext _conditions;

        public AttackRun(Dnd5eCharacter character, CharacterSheet sheet, IEnumerable<EquippedWeapon> weapons)
        {
            _character = character;
            _sheet = sheet;
            _str = _sheet.Modifier(Abilities.Str);
            _dex = _sheet.Modifier(Abilities.Dex);
            _conditions = _sheet.Conditions;
            (_martialArtsDie, _martialArts) = MartialArtsOf(_character, _sheet);
            _weaponKeys = _character.Proficiencies
                .Where(p => p.Type == ProficiencyType.Weapon)
                .Select(p => Slug(p.Key))
                .ToHashSet(StringComparer.Ordinal);

            _globalAttack = ItemBonuses(_sheet.ItemEffects.Where(e => e.Kind == ItemModifierKind.AttackBonus));
            _globalDamage = ItemBonuses(_sheet.ItemEffects.Where(e => e.Kind == ItemModifierKind.DamageBonus));
            _featureAttack = _sheet.FeatureModifiers.Where(m => m.Kind == ItemModifierKind.AttackBonus).ToList();
            _featureDamage = _sheet.FeatureModifiers.Where(m => m.Kind == ItemModifierKind.DamageBonus).ToList();
            _equippedWeapons = weapons.Select(w => ItemModes.Apply(w, null)).Where(w => w.Item.Kind == ItemCategory.Weapon).ToList();
            _powerAttacks = _sheet.FeatureModifiers.Where(m => m.Kind == ItemModifierKind.PowerAttack && m.Value > 0).ToList();

            _criticals = _sheet.FeatureModifiers.Where(m => m.Kind == ItemModifierKind.CriticalRange && (m.Target is null or ModifierTargets.Weapon)).ToList();
        }

        public List<AttackValue> Build()
        {
            var attacks = new List<AttackValue>();
            foreach (var weapon in _equippedWeapons)
            {
                attacks.Add(WeaponAttack(weapon));
            }

            foreach (var natural in _sheet.NaturalWeapons.Where(n => ConditionEvaluator.Holds(n.Weapon.Condition, _sheet.Conditions)))
            {
                attacks.Add(NaturalAttack(natural));
            }

            attacks.Add(UnarmedAttack());
            return attacks;
        }

        PowerAttackValue? PowerAttack(bool ranged, bool heavy, bool proficient, ConditionContext context)
        {
            if (!proficient)
            {
                return null;
            }

            var best = _powerAttacks
                .Where(m => (ranged ? m.Target == ModifierTargets.Ranged : heavy && m.Target == ModifierTargets.Heavy) && ConditionEvaluator.Holds(m.Condition, context))
                .OrderByDescending(m => m.Value)
                .FirstOrDefault();
            return best is null ? null : new PowerAttackValue(best.Value, best.Value * 2, best.Label);
        }

        (int Range, string? Source) Critical(ConditionContext context)
        {
            var best = _criticals
                .Where(m => m.Value is >= 2 and < SheetCalculator.DefaultCriticalRange && ConditionEvaluator.Holds(m.Condition, context))
                .OrderBy(m => m.Value)
                .FirstOrDefault();
            return best is null ? (SheetCalculator.DefaultCriticalRange, null) : (best.Value, best.Label);
        }
    }
}

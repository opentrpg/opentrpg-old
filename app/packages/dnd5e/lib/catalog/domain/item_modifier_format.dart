import '../../characters/domain/character_format.dart'
    show formatModifier, skillIndexes, skillLabel;
import '../../l10n/dnd5e_l10n.dart';
import '../../ui/measure_format.dart';
import '../data/models.dart' show ItemModifier, titleFromIndex;
import 'catalog_format.dart' show abilityLabel;

String itemModifierKindLabel(Dnd5eLocalizations l, String kind) => switch (kind) {
  'AbilityBonus' => l.itemModifierKindAbilityBonus,
  'AbilitySet' => l.itemModifierKindAbilitySet,
  'SaveBonus' => l.itemModifierKindSaveBonus,
  'SkillBonus' => l.itemModifierKindSkillBonus,
  'ArmorClassBonus' => l.itemModifierKindArmorClassBonus,
  'AttackBonus' => l.itemModifierKindAttackBonus,
  'DamageBonus' => l.itemModifierKindDamageBonus,
  'SpeedBonus' => l.itemModifierKindSpeedBonus,
  'HitPointsMaxBonus' => l.itemModifierKindHitPointsMaxBonus,
  'InitiativeBonus' => l.itemModifierKindInitiativeBonus,
  _ => kind,
};

bool modifierTargetsAbility(String kind) => kind == 'AbilityBonus' || kind == 'AbilitySet';

bool modifierTargetsSave(String kind) => kind == 'SaveBonus';

bool modifierTargetsSkill(String kind) => kind == 'SkillBonus';

bool modifierHasTarget(String kind) =>
    modifierTargetsAbility(kind) || modifierTargetsSave(kind) || modifierTargetsSkill(kind);

List<String> get modifierSkillIndexes => skillIndexes.toList();

String describeItemModifier(Dnd5eLocalizations l, ItemModifier m) {
  final value = formatModifier(m.value);
  final target = m.target;
  switch (m.kind) {
    case 'AbilityBonus':
      return target == null
          ? l.itemModifierAbilityBonusAny(value)
          : l.itemModifierAbilityBonus(value, abilityLabel(l, target));
    case 'AbilitySet':
      return target == null
          ? l.itemModifierAbilitySetAny(m.value)
          : l.itemModifierAbilitySet(abilityLabel(l, target), m.value);
    case 'SaveBonus':
      return target == null
          ? l.itemModifierSaveBonusAll(value)
          : l.itemModifierSaveBonus(value, abilityLabel(l, target));
    case 'SkillBonus':
      return target == null
          ? l.itemModifierSkillBonusAll(value)
          : l.itemModifierSkillBonus(value, skillLabel(l, target));
    case 'ArmorClassBonus':
      return l.itemModifierArmorClassBonus(value);
    case 'AttackBonus':
      return l.itemModifierAttackBonus(value);
    case 'DamageBonus':
      return l.itemModifierDamageBonus(value);
    case 'SpeedBonus':
      return l.itemModifierSpeedBonus('${m.value < 0 ? '-' : '+'}${formatFeet(m.value.abs())}');
    case 'HitPointsMaxBonus':
      return l.itemModifierHitPointsMaxBonus(value);
    case 'InitiativeBonus':
      return l.itemModifierInitiativeBonus(value);
    case 'ResourceMaxBonus':
      return l.itemModifierResourceMaxBonus(
        value,
        target == null ? l.itemModifierAnyResource : titleFromIndex(target),
      );
    default:
      return '${m.kind} $value';
  }
}

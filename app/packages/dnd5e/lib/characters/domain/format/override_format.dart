import '../../../catalog/data/models.dart' show titleFromIndex;
import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import 'ability_format.dart';
import 'skill_format.dart';

String overrideFieldLabel(Dnd5eLocalizations l, String field) {
  final fixed = switch (field) {
    'hitPointsMax' => l.characterFormatOverrideHitPointsMax,
    'armorClass' => l.characterFormatOverrideArmorClass,
    'speed' => l.characterFormatOverrideSpeed,
    'initiative' => l.characterFormatOverrideInitiative,
    'proficiencyBonus' => l.characterFormatOverrideProficiencyBonus,
    'passivePerception' => l.characterFormatOverridePassivePerception,
    'spellSaveDc' => l.characterFormatOverrideSpellSaveDc,
    'spellAttackBonus' => l.characterFormatOverrideSpellAttackBonus,
    _ => null,
  };
  if (fixed != null) return fixed;
  final dot = field.indexOf('.');
  if (dot < 0) return field;
  final prefix = field.substring(0, dot);
  final rest = field.substring(dot + 1);
  return switch (prefix) {
    'ability' => l.characterFormatOverrideAbilityScore(abilityNameOfKey(l, rest)),
    'save' => l.characterFormatOverrideSave(abilityNameOfKey(l, rest)),
    'skill' => l.characterFormatOverrideSkill(skillLabel(l, rest)),
    'spellcastingAbility' => l.characterFormatOverrideSpellcastingAbility(titleFromIndex(rest)),
    _ => field,
  };
}

final List<String> overrideFields = [
  'hitPointsMax',
  'armorClass',
  'speed',
  'initiative',
  'proficiencyBonus',
  'passivePerception',
  'spellSaveDc',
  'spellAttackBonus',
  for (final a in abilityKeys) 'ability.$a',
  for (final a in abilityKeys) 'save.$a',
  for (final s in skillIndexes) 'skill.$s',
];

List<String> spellcastingAbilityFields(Iterable<String> classIndexes) => [
  for (final index in classIndexes) 'spellcastingAbility.$index',
];

String? abilityOfOverrideValue(int value) =>
    value >= 1 && value <= abilityKeys.length ? abilityKeys[value - 1] : null;

import 'dart:math' as math;

import 'package:opentrpg_core/features/dice/domain/dice_expression.dart';

import '../../catalog/data/models.dart' show SpellDetail;
import '../models.dart';

bool isCombatSpell(SpellDetail spell) =>
    spell.attackType != null ||
    spell.dcAbility != null ||
    spell.damageAtSlotLevel.isNotEmpty ||
    spell.damageAtCharacterLevel.isNotEmpty ||
    spell.healAtSlotLevel.isNotEmpty;

bool isCastable(CharacterDetail character, CharacterSpell spell, int level) {
  if (level == 0 || spell.isPrepared || spell.alwaysPrepared) return true;
  final casting = character.sheet.spellcasting
      .where((s) => s.classIndex == spell.classIndex)
      .firstOrNull;
  return casting == null || casting.preparedMax == null;
}

int countedPreparedSpells(CharacterDetail character, String classIndex) => {
  for (final s in character.spells)
    if (s.classIndex == classIndex && s.isPrepared && !s.alwaysPrepared && (s.level ?? 0) > 0)
      s.spellIndex,
}.length;

Spellcasting? spellcastingFor(CharacterDetail character, CharacterSpell spell) {
  final all = character.sheet.spellcasting;
  return all.where((s) => s.classIndex == spell.classIndex).firstOrNull ?? all.firstOrNull;
}

String? scaledValue(Map<int, String> table, int level) {
  if (table.isEmpty) return null;
  final levels = table.keys.toList()..sort();
  var chosen = levels.first;
  for (final l in levels) {
    if (l <= level) chosen = l;
  }
  return table[chosen];
}

String withModifier(String formula, int modifier) {
  final text = formula.replaceAll(RegExp(r'\s+'), '');
  return text.replaceAll(RegExp(r'\+?MOD', caseSensitive: false), bonusSuffix(modifier));
}

List<int> hitPointCastLevels(int spellLevel, Spellcasting casting) {
  if (spellLevel <= 0) return const [0];
  final max = math.min(casting.maxSpellLevel, casting.hitPointCost.length);
  if (max < spellLevel) return [spellLevel];
  return [for (var l = spellLevel; l <= max; l++) l];
}

int hitPointCastCost(Spellcasting casting, int level) =>
    level >= 1 && level <= casting.hitPointCost.length ? casting.hitPointCost[level - 1] : 0;

List<int> castLevels(int spellLevel, List<SpellSlot> slots, SpellSlot? pact) {
  if (spellLevel <= 0) return const [0];
  final levels = <int>{
    for (final s in slots)
      if (s.level >= spellLevel && s.max > 0) s.level,
    if (pact != null && pact.level >= spellLevel) pact.level,
  }.toList()..sort();
  return levels.isEmpty ? [spellLevel] : levels;
}

({String dice, bool byCharacterLevel})? spellDamageSource(
  SpellDetail spell, {
  required int castLevel,
  required int characterLevel,
}) {
  if (spell.level == 0 && spell.damageAtCharacterLevel.isNotEmpty) {
    return (
      dice: scaledValue(spell.damageAtCharacterLevel, characterLevel)!,
      byCharacterLevel: true,
    );
  }
  final bySlot = scaledValue(spell.damageAtSlotLevel, castLevel);
  if (bySlot != null) return (dice: bySlot, byCharacterLevel: false);
  final byCharacter = scaledValue(spell.damageAtCharacterLevel, characterLevel);
  return byCharacter == null ? null : (dice: byCharacter, byCharacterLevel: true);
}

String? spellDamageExpression(
  SpellDetail spell, {
  required int castLevel,
  required int characterLevel,
  bool critical = false,
}) {
  final dice = spellDamageSource(spell, castLevel: castLevel, characterLevel: characterLevel)?.dice;
  if (dice == null) return null;
  final text = dice.replaceAll(RegExp(r'\s+'), '');
  if (!critical) return text;
  return DiceExpression.tryParse(text)?.doubleDice().toString() ?? text;
}

String? spellHealExpression(SpellDetail spell, {required int castLevel, required int modifier}) {
  final formula = scaledValue(spell.healAtSlotLevel, castLevel);
  return formula == null ? null : withModifier(formula, modifier);
}

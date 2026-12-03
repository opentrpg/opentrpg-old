import 'package:opentrpg_dnd5e/characters/models.dart';

import 'fakes.dart';
import 'character_fakes_base.dart';
import 'character_fakes_combat.dart';

mixin FakeSpellCastOps on FakeCharactersBase, FakeCombatTrackingOps {
  final List<({String spellIndex, String? classIndex, int? level, bool ritual})> spellCasts = [];

  final List<({String classIndex, int spellLevel})> hitPointCasts = [];

  int hitPointCastCostPerLevel = 2;

  @override
  Future<SpellCastResult> castSpell(
    String id,
    String spellIndex, {
    String? classIndex,
    int? level,
    bool ritual = false,
  }) async {
    failIfConfigured();
    spellCasts.add((spellIndex: spellIndex, classIndex: classIndex, level: level, ritual: ritual));
    final json = characterJson(id);
    Future<SpellCastResult> result(SpellCastCost cost, {int? usesLeft, int? lost}) async =>
        SpellCastResult(
          character: await get(id),
          cost: cost,
          slotLevel: cost == SpellCastCost.atWill ? null : level,
          usesLeft: usesLeft,
          hitPointsLost: lost,
        );
    if (ritual) return result(SpellCastCost.ritual);
    if (level == null) return result(SpellCastCost.cantrip);
    final atWill = (json['spells'] as List? ?? const []).any(
      (s) => s['spellIndex'] == spellIndex && s['classIndex'] == classIndex && s['atWill'] == true,
    );
    if (atWill) return result(SpellCastCost.atWill);
    final combat = json['combat'] as Map? ?? const {};
    final key = '$classIndex.$spellIndex';
    for (final r in (combat['resources'] as List? ?? const [])) {
      if (r['key'] != key) continue;
      if ((r['used'] as int) >= (r['max'] as int)) throw dioError(400);
      await spendResource(id, r['id'] as String);
      return result(SpellCastCost.use, usesLeft: (r['max'] as int) - (r['used'] as int) - 1);
    }
    final sheet = json['sheet'] as Map? ?? const {};
    for (final casting in (sheet['spellcasting'] as List? ?? const [])) {
      if (casting['classIndex'] != classIndex || casting['progression'] != 'hitPoints') continue;
      hitPointCasts.add((classIndex: classIndex!, spellLevel: level));
      final lost = level * hitPointCastCostPerLevel;
      json['hitPointsCurrent'] = ((json['hitPointsCurrent'] as int? ?? 0) - lost).clamp(0, 1 << 30);
      return result(SpellCastCost.hitPoints, lost: lost);
    }
    for (final slot in (combat['spellSlots'] as List? ?? const [])) {
      if (slot['level'] == level && (slot['used'] as int) < (slot['max'] as int)) {
        await spendSpellSlot(id, level);
        return result(SpellCastCost.slot);
      }
    }
    final pact = combat['pactSlots'];
    if (pact is Map && pact['level'] == level && (pact['used'] as int) < (pact['max'] as int)) {
      slotSpends.add((level: 0, amount: 1));
      changeCombat(id, (combat) => combat['pactSlots']['used'] = (pact['used'] as int) + 1);
      return result(SpellCastCost.pactSlot);
    }
    throw dioError(400, data: {'detail': 'No quedan espacios de nivel $level.'});
  }
}

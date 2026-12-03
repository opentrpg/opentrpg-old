import 'package:opentrpg_dnd5e/characters/models.dart';

import 'character_fakes_base.dart';

mixin FakeCombatTrackingOps on FakeCharactersBase {
  final List<CombatPatch> combatPatches = [];
  final List<String?> concentrationCalls = [];
  final List<({int level, int amount})> slotSpends = [];
  final List<({int level, int amount})> slotRestores = [];
  final List<({String id, int amount})> resourceSpends = [];
  final List<({String id, int amount})> resourceRestores = [];
  final List<Map<String, int>> shortRests = [];
  final List<Map<String, Object>> shortRestEntityHitDice = [];
  int longRests = 0;
  final List<String> revives = [];

  @override
  Future<CharacterDetail> revive(String id) async {
    failIfConfigured();
    revives.add(id);
    characterJson(id)
      ..['isDead'] = false
      ..['hitPointsCurrent'] = 1
      ..['deathSaveSuccesses'] = 0
      ..['deathSaveFailures'] = 0;
    return get(id);
  }

  @override
  Future<CharacterDetail> patchCombat(String id, CombatPatch patch) async {
    failIfConfigured();
    combatPatches.add(patch);
    final json = characterJson(id);
    final body = patch.toJson();
    for (final key in body.keys) {
      json[key] = body[key];
    }
    return get(id);
  }

  @override
  Future<void> setConcentration(String id, String? spellIndex) async {
    failIfConfigured();
    concentrationCalls.add(spellIndex);
    characterJson(id)['concentratingOnSpellIndex'] = spellIndex;
  }

  @override
  Future<void> spendSpellSlot(String id, int level, {int amount = 1}) async {
    failIfConfigured();
    slotSpends.add((level: level, amount: amount));
    changeCombat(id, (combat) {
      for (final slot in (combat['spellSlots'] as List? ?? const [])) {
        if (slot['level'] == level) slot['used'] = (slot['used'] as int) + amount;
      }
    });
  }

  @override
  Future<void> restoreSpellSlot(String id, int level, {int amount = 1}) async {
    failIfConfigured();
    slotRestores.add((level: level, amount: amount));
    changeCombat(id, (combat) {
      for (final slot in (combat['spellSlots'] as List? ?? const [])) {
        if (slot['level'] == level) slot['used'] = (slot['used'] as int) - amount;
      }
    });
  }

  @override
  Future<void> spendResource(String id, String resourceId, {int amount = 1}) async {
    failIfConfigured();
    resourceSpends.add((id: resourceId, amount: amount));
    changeCombat(id, (combat) {
      for (final r in (combat['resources'] as List? ?? const [])) {
        if (r['id'] == resourceId) r['used'] = (r['used'] as int) + amount;
      }
    });
  }

  @override
  Future<void> restoreResource(String id, String resourceId, {int amount = 1}) async {
    failIfConfigured();
    resourceRestores.add((id: resourceId, amount: amount));
    changeCombat(id, (combat) {
      for (final r in (combat['resources'] as List? ?? const [])) {
        if (r['id'] == resourceId) r['used'] = (r['used'] as int) - amount;
      }
    });
  }

  int initiativeRecharges = 0;
  final List<({String id, int value})> rechargeRolls = [];

  @override
  Future<CharacterDetail> rechargeOnInitiative(String id) async {
    failIfConfigured();
    initiativeRecharges++;
    changeCombat(id, (combat) {
      for (final r in (combat['resources'] as List? ?? const [])) {
        if (r['recharge'] == 'Initiative') r['used'] = 0;
      }
    });
    return get(id);
  }

  @override
  Future<({CharacterDetail character, bool recharged})> rechargeRoll(
    String id,
    String resourceId,
    int value,
  ) async {
    failIfConfigured();
    rechargeRolls.add((id: resourceId, value: value));
    var recharged = false;
    changeCombat(id, (combat) {
      for (final r in (combat['resources'] as List? ?? const [])) {
        final roll = r['rechargeRoll'] as Map?;
        if (r['id'] == resourceId && roll != null && value >= (roll['min'] as int)) {
          r['used'] = 0;
          recharged = true;
        }
      }
    });
    return (character: await get(id), recharged: recharged);
  }

  @override
  Future<CharacterDetail> shortRest(
    String id, {
    Map<String, int> hitDice = const {},
    Map<String, Object>? entityHitDice,
  }) async {
    failIfConfigured();
    shortRests.add(hitDice);
    if (entityHitDice != null) shortRestEntityHitDice.add(entityHitDice);
    return get(id);
  }

  @override
  Future<CharacterDetail> longRest(String id) async {
    failIfConfigured();
    longRests++;
    return get(id);
  }
}

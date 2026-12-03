import '../models.dart';
import 'repository_base.dart';

mixin CharacterCombatApi on Dnd5eRepositoryBase {
  Future<DamageResult> applyDamage(String id, int amount) async {
    final json = await jsonRequest(
      'POST',
      '$dnd5eRoot/characters/$id/damage',
      data: {'amount': amount},
    );
    final character = json['character'];
    final outcome = json['outcome'];
    return DamageResult(
      character: CharacterDetail.fromJson(
        character is Map ? Map<String, dynamic>.from(character) : json,
      ),
      outcome: DamageOutcome.fromJson(outcome is Map ? Map<String, dynamic>.from(outcome) : {}),
    );
  }

  Future<CharacterDetail> saveResourceRolls(String id, String resourceId, List<int> values) async =>
      CharacterDetail.fromJson(
        await jsonRequest(
          'POST',
          '$dnd5eRoot/characters/$id/resources/$resourceId/rolls',
          data: {'values': values},
        ),
      );

  Future<CharacterDetail> rechargeOnInitiative(String id) async => CharacterDetail.fromJson(
    await jsonRequest('POST', '$dnd5eRoot/characters/$id/resources/initiative'),
  );

  Future<({CharacterDetail character, bool recharged})> rechargeRoll(
    String id,
    String resourceId,
    int value,
  ) async {
    final json = await jsonRequest(
      'POST',
      '$dnd5eRoot/characters/$id/resources/$resourceId/recharge-roll',
      data: {'value': value},
    );
    return (
      character: CharacterDetail.fromJson(Map<String, dynamic>.from(json['character'] as Map)),
      recharged: json['recharged'] == true,
    );
  }

  Future<CharacterDetail> patchCombat(String id, CombatPatch patch) async =>
      CharacterDetail.fromJson(
        await jsonRequest('PATCH', '$dnd5eRoot/characters/$id/combat', data: patch.toJson()),
      );

  Future<void> setConcentration(String id, String? spellIndex) async {
    await client.dio.post<void>(
      '$dnd5eRoot/characters/$id/concentration',
      data: {'spellIndex': spellIndex},
    );
  }

  Future<void> spendSpellSlot(String id, int level, {int amount = 1}) async {
    await client.dio.post<void>(
      '$dnd5eRoot/characters/$id/spell-slots/$level/spend',
      data: {'amount': amount},
    );
  }

  Future<void> restoreSpellSlot(String id, int level, {int amount = 1}) async {
    await client.dio.post<void>(
      '$dnd5eRoot/characters/$id/spell-slots/$level/restore',
      data: {'amount': amount},
    );
  }

  Future<void> spendResource(String id, String resourceId, {int amount = 1}) async {
    await client.dio.post<void>(
      '$dnd5eRoot/characters/$id/resources/$resourceId/spend',
      data: {'amount': amount},
    );
  }

  Future<void> restoreResource(String id, String resourceId, {int amount = 1}) async {
    await client.dio.post<void>(
      '$dnd5eRoot/characters/$id/resources/$resourceId/restore',
      data: {'amount': amount},
    );
  }

  Future<CharacterResource> createResource(
    String id, {
    required String name,
    required int max,
    required Recharge recharge,
  }) async => CharacterResource.fromJson(
    await jsonRequest(
      'POST',
      '$dnd5eRoot/characters/$id/resources',
      data: {'name': name, 'max': max, 'recharge': recharge.apiValue},
    ),
  );

  Future<void> deleteResource(String id, String resourceId) async {
    await client.dio.delete<void>('$dnd5eRoot/characters/$id/resources/$resourceId');
  }

  Future<CharacterDetail> shortRest(String id, {Map<String, int> hitDice = const {}}) async =>
      CharacterDetail.fromJson(
        await jsonRequest(
          'POST',
          '$dnd5eRoot/characters/$id/rest/short',
          data: {'hitDice': hitDice},
        ),
      );

  Future<CharacterDetail> longRest(String id) async =>
      CharacterDetail.fromJson(await jsonRequest('POST', '$dnd5eRoot/characters/$id/rest/long'));

  Future<CharacterDetail> classAction(
    String id,
    String action, [
    Map<String, dynamic> body = const {},
  ]) async => CharacterDetail.fromJson(
    await jsonRequest('POST', '$dnd5eRoot/characters/$id/class-actions/$action', data: body),
  );

  Future<PanelRunResult> runClassAction(
    String id,
    String classIndex,
    String rowId,
    Map<String, Object?> params,
  ) async {
    final json = await jsonRequest(
      'POST',
      '$dnd5eRoot/characters/$id/class-actions',
      data: {'classIndex': classIndex, 'row': rowId, 'params': params},
    );
    final character = json['character'];
    final results = json['results'];
    return PanelRunResult(
      character: CharacterDetail.fromJson(
        character is Map ? Map<String, dynamic>.from(character) : json,
      ),
      results: [
        if (results is List)
          for (final r in results)
            if (r is Map) PanelEffectResult.fromJson(Map<String, dynamic>.from(r)),
      ],
    );
  }

  Future<DivineSmiteResult> divineSmite(String id, int slotLevel) async {
    final json = await jsonRequest(
      'POST',
      '$dnd5eRoot/characters/$id/class-actions/divine-smite',
      data: {'slotLevel': slotLevel},
    );
    final character = json['character'];
    return DivineSmiteResult(
      character: CharacterDetail.fromJson(
        character is Map ? Map<String, dynamic>.from(character) : json,
      ),
      damageDice: json['damageDice'] is String ? json['damageDice'] as String : '',
    );
  }

  Future<SpellCastResult> castSpell(
    String id,
    String spellIndex, {
    String? classIndex,
    int? level,
    bool ritual = false,
  }) async {
    final json = await jsonRequest(
      'POST',
      '$dnd5eRoot/characters/$id/spells/${Uri.encodeComponent(spellIndex)}/cast',
      data: {'classIndex': ?classIndex, 'level': ?level, if (ritual) 'ritual': true},
    );
    return SpellCastResult.fromJson(json);
  }
}

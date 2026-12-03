import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/network/api_client.dart';

import 'encounter_models.dart';
import 'own_encounter.dart';

class EncounterRepository {
  EncounterRepository(this._client);

  final ApiClient _client;

  static String path(String campaignId) => '/api/v1/systems/dnd5e/campaigns/$campaignId/encounter';

  static Encounter _parse(Object? json) =>
      json is Map ? Encounter.fromJson(Map<String, dynamic>.from(json)) : const Encounter();

  Future<Encounter> get(String campaignId) async =>
      _parse((await _client.dio.get<Map<String, dynamic>>(path(campaignId))).data);

  Future<Encounter> add(
    String campaignId, {
    String? characterId,
    List<String>? characterIds,
    String? creatureIndex,
    int? count,
    int? initiative,
    bool party = false,
  }) async => _parse(
    (await _client.dio.post<Map<String, dynamic>>(
      '${path(campaignId)}/combatants',
      data: {
        'characterId': ?characterId,
        'characterIds': ?characterIds,
        'creatureIndex': ?creatureIndex,
        'count': ?count,
        'initiative': ?initiative,
        if (party) 'party': true,
      },
    )).data,
  );

  Future<Encounter> update(
    String campaignId,
    String combatantId, {
    String? name,
    int? initiative,
    bool clearInitiative = false,
    Attitude? attitude,
    String? portraitFileId,
    bool clearPortrait = false,
  }) async => _parse(
    (await _client.dio.patch<Map<String, dynamic>>(
      '${path(campaignId)}/combatants/$combatantId',
      data: {
        'name': ?name,
        if (initiative != null || clearInitiative) 'initiative': initiative,
        'attitude': ?attitude?.apiValue,
        if (portraitFileId != null || clearPortrait) 'portraitFileId': portraitFileId,
      },
    )).data,
  );

  Future<Encounter> remove(String campaignId, String combatantId) async => _parse(
    (await _client.dio.delete<Map<String, dynamic>>('${path(campaignId)}/combatants/$combatantId'))
        .data,
  );

  Future<Encounter> turn(String campaignId, {required bool next}) async => _parse(
    (await _client.dio.post<Map<String, dynamic>>(
      '${path(campaignId)}/turn',
      data: {'direction': next ? 'next' : 'previous'},
    )).data,
  );

  Future<Encounter> end(String campaignId) async =>
      _parse((await _client.dio.post<Map<String, dynamic>>('${path(campaignId)}/end')).data);

  Future<Encounter> clear(String campaignId) async =>
      _parse((await _client.dio.delete<Map<String, dynamic>>(path(campaignId))).data);

  Future<OwnEncounter> mine(String campaignId) async => OwnEncounter.fromJson(
    (await _client.dio.get<Map<String, dynamic>>('${path(campaignId)}/mine')).data,
  );

  Future<OwnEncounter> setOwnInitiative(
    String campaignId,
    String combatantId,
    int initiative,
  ) async => OwnEncounter.fromJson(
    (await _client.dio.put<Map<String, dynamic>>(
      '${path(campaignId)}/combatants/$combatantId/initiative',
      data: {'initiative': initiative},
    )).data,
  );

  Future<Encounter> hitPoints(String campaignId, List<HitPointsChange> changes) async => _parse(
    (await _client.dio.post<Map<String, dynamic>>(
      '${path(campaignId)}/hit-points',
      data: [for (final c in changes) c.toJson()],
    )).data,
  );
}

final encounterRepositoryProvider = Provider<EncounterRepository>(
  (ref) => EncounterRepository(ref.watch(apiClientProvider)),
);

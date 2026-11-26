import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/network/api_client.dart';

import 'encounter_models.dart';

/// The fight in progress under `/api/v1/systems/dnd5e/campaigns/{id}/encounter`
/// (at least DM). Every write answers with the whole fight.
class EncounterRepository {
  EncounterRepository(this._client);

  final ApiClient _client;

  static String path(String campaignId) => '/api/v1/systems/dnd5e/campaigns/$campaignId/encounter';

  static Encounter _parse(Object? json) =>
      json is Map ? Encounter.fromJson(Map<String, dynamic>.from(json)) : const Encounter();

  Future<Encounter> get(String campaignId) async =>
      _parse((await _client.dio.get<Map<String, dynamic>>(path(campaignId))).data);

  /// A character of the campaign ([characterId]) or [count] creatures of the
  /// compendium ([creatureIndex]).
  Future<Encounter> add(
    String campaignId, {
    String? characterId,
    String? creatureIndex,
    int? count,
    int? initiative,
    bool party = false,
  }) async => _parse(
    (await _client.dio.post<Map<String, dynamic>>(
      '${path(campaignId)}/combatants',
      data: {
        'characterId': ?characterId,
        'creatureIndex': ?creatureIndex,
        'count': ?count,
        'initiative': ?initiative,
        if (party) 'party': true,
      },
    )).data,
  );

  /// Changes the given fields; [clearInitiative] and [clearPortrait] send an
  /// explicit null.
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
    (await _client.dio.delete<Map<String, dynamic>>(
      '${path(campaignId)}/combatants/$combatantId',
    )).data,
  );

  /// "next" or "previous".
  Future<Encounter> turn(String campaignId, {required bool next}) async => _parse(
    (await _client.dio.post<Map<String, dynamic>>(
      '${path(campaignId)}/turn',
      data: {'direction': next ? 'next' : 'previous'},
    )).data,
  );

  /// Ends the fight: no combatants, round 1.
  /// Ends the fight: the allies stay for the next one, without initiative.
  Future<Encounter> end(String campaignId) async =>
      _parse((await _client.dio.post<Map<String, dynamic>>('${path(campaignId)}/end')).data);

  Future<Encounter> clear(String campaignId) async =>
      _parse((await _client.dio.delete<Map<String, dynamic>>(path(campaignId))).data);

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

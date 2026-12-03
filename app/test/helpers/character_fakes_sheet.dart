import 'package:opentrpg_dnd5e/characters/models.dart';

import 'character_fakes_base.dart';
import 'character_fakes_change_json.dart';
import 'character_fakes_json.dart';
import 'fakes.dart';

mixin FakeCharacterSheetOps on FakeCharactersBase {
  @override
  Future<List<CharacterSummary>> listByCampaign(String campaignId) async {
    failIfConfigured();
    return [
      for (final json in characterJsons.values)
        if (json['campaignId'] == campaignId && _listedFor(json)) _summaryOf(json),
    ];
  }

  bool _listedFor(Map<String, dynamic> json) =>
      isDm ||
      json['ownerUserId'] == currentUserId ||
      (json['ownerUserId'] != null && json['status'] == 'Active');

  @override
  Future<CharacterSummary> summary(String campaignId, String id) async {
    failIfConfigured();
    final json = characterJson(id);
    if (json['campaignId'] != campaignId) throw dioError(404);
    return _summaryOf(json);
  }

  CharacterSummary _summaryOf(Map<String, dynamic> json) => CharacterSummary.fromJson({
    ...json,
    'hitPointsMax': (json['sheet'] as Map)['hitPointsMax'],
    'hitPointsCurrent': json['hitPointsCurrent'],
  });

  @override
  Future<CharacterDetail> create(
    String campaignId, {
    required String name,
    ({String? userId})? owner,
    Map<String, Object?>? system,
  }) async {
    failIfConfigured();
    created.add((name: name, owner: owner));
    final id = 'new${created.length}';
    characterJsons[id] = makeCharacterJson(
      id: id,
      campaignId: campaignId,
      name: name,
      ownerUserId: owner == null ? currentUserId : owner.userId,
    );
    return CharacterDetail.fromJson(characterJsons[id]!);
  }

  @override
  Future<CharacterDetail> get(String id) async {
    failIfConfigured();
    final json = characterJson(id);
    return CharacterDetail.fromJson({
      ...json,
      'pendingChangeRequests': [
        for (final r in requests)
          if (r.characterId == id && r.isPending)
            makeChangeRequestJson(
              id: r.id,
              characterId: id,
              type: r.type.apiValue,
              payload: r.payload,
            ),
      ],
    });
  }

  @override
  Future<SheetSaveResult> patchSheet(String id, SheetPatch patch) async {
    failIfConfigured();
    patches.add(patch);
    final json = characterJson(id);
    final payload = patch.toJson();
    for (final key in const ['heightInches', 'weightPounds']) {
      if (payload.containsKey(key)) json[key] = payload.remove(key);
    }
    if (json['status'] == 'Active' && !isDm && payload.isNotEmpty) {
      final request = makeChangeRequest(
        id: 'cr${requests.length + 1}',
        requestedByUserId: currentUserId,
        payload: payload,
      );
      requests.add(request);
      return PendingApproval(request);
    }
    if (patch.name != null) json['name'] = patch.name;
    return Saved(CharacterDetail.fromJson(json));
  }

  @override
  Future<ChangeRequest> submit(String id) async {
    failIfConfigured();
    submitted.add(id);
    final request = makeChangeRequest(
      id: 'cr${requests.length + 1}',
      requestedByUserId: currentUserId,
      type: 'Activate',
      payload: const {},
    );
    requests.add(request);
    return request;
  }

  @override
  Future<CharacterDetail> activate(String id) async {
    failIfConfigured();
    activated.add(id);
    characterJson(id)['status'] = 'Active';
    return get(id);
  }

  @override
  Future<CharacterDetail> setPortrait(String id, String? fileId) async {
    failIfConfigured();
    portraits.add(fileId);
    characterJson(id)['portraitUrl'] = fileId == null ? null : '/api/v1/files/$fileId';
    return get(id);
  }

  @override
  Future<void> delete(String id) async {
    failIfConfigured();
    deleted.add(id);
    characterJsons.remove(id);
  }

  final List<({String id, String? ownerUserId})> ownerChanges = [];

  @override
  Future<CharacterDetail> setOwner(String id, String? ownerUserId) async {
    failIfConfigured();
    ownerChanges.add((id: id, ownerUserId: ownerUserId));
    characterJson(id)['ownerUserId'] = ownerUserId;
    characterJson(id).remove('previousOwnerName');
    return get(id);
  }
}

import 'dart:convert';

import 'package:opentrpg_dnd5e/characters/models.dart';

import 'fakes.dart';
import 'character_fakes_base.dart';

mixin FakeRestLevelUpOps on FakeCharactersBase {
  final List<({String kind, Map<String, int> hitDice})> restRequests = [];
  int restCancellations = 0;

  @override
  Future<RestRequest> requestRest(
    String id,
    String kind, {
    Map<String, Object?> payload = const {},
  }) async {
    failIfConfigured();
    final hitDice = Map<String, int>.of(payload['hitDice'] as Map<String, int>? ?? const {});
    restRequests.add((kind: kind, hitDice: hitDice));
    final json = characterJson(id);
    if (json['pendingRest'] != null) throw dioError(409);
    final request = RestRequest(
      id: 'rr${restRequests.length}',
      campaignId: json['campaignId'] as String,
      characterId: id,
      kind: kind,
      payload: {'hitDice': hitDice},
    );
    json['pendingRest'] = {
      'id': request.id,
      'kind': '${kind[0].toUpperCase()}${kind.substring(1)}',
      'hitDice': hitDice,
      'requestedAt': DateTime.utc(2026, 10, 1, 20).toIso8601String(),
    };
    return request;
  }

  @override
  Future<void> cancelRestRequest(String id) async {
    failIfConfigured();
    restCancellations++;
    final json = characterJson(id);
    if (json['pendingRest'] == null) throw dioError(404);
    json['pendingRest'] = null;
  }

  final Map<String, Map<String, dynamic>> levelUpPlans = {};

  final List<String?> levelUpPlanRequests = [];

  final List<Map<String, dynamic>> levelUpBodies = [];

  Object? levelUpPlanError;
  Object? levelUpError;

  @override
  Future<LevelUpPlan> levelUpPlan(String id, {String? classIndex}) async {
    failIfConfigured();
    levelUpPlanRequests.add(classIndex);
    if (levelUpPlanError != null) throw levelUpPlanError!;
    final json = levelUpPlans[classIndex ?? ''] ?? levelUpPlans[''];
    if (json == null) throw dioError(409);
    return LevelUpPlan.fromJson(jsonDecode(jsonEncode(json)) as Map<String, dynamic>);
  }

  final List<String> levelGrantsSeen = [];

  @override
  Future<void> markLevelGrantSeen(String id) async {
    failIfConfigured();
    levelGrantsSeen.add(id);
  }

  final Map<String, List<Map<String, dynamic>>> restReplacementChoices = {};

  @override
  Future<List<LevelUpChoice>> restReplacements(String id, String kind) async {
    failIfConfigured();
    return [for (final c in restReplacementChoices[kind] ?? const []) LevelUpChoice.fromJson(c)];
  }

  @override
  Future<CharacterDetail> applyLevelUp(String id, LevelUpRequest request) async {
    failIfConfigured();
    levelUpBodies.add(jsonDecode(jsonEncode(request.toJson())) as Map<String, dynamic>);
    if (levelUpError != null) throw levelUpError!;
    final json = characterJson(id);
    final classes = [
      for (final c in (json['classes'] as List? ?? const [])) Map<String, dynamic>.from(c as Map),
    ];
    final existing = classes.where((c) => c['classIndex'] == request.classIndex).firstOrNull;
    if (existing != null) {
      existing['level'] = (existing['level'] as int) + 1;
    } else if (request.classIndex != null) {
      classes.add({'classIndex': request.classIndex, 'className': request.classIndex, 'level': 1});
    }
    json['classes'] = classes;
    json['pendingLevelUpTo'] = null;
    return get(id);
  }

  void setPendingLevelUp(String id, int? level) => characterJson(id)['pendingLevelUpTo'] = level;

  void approvePendingRest(String id, {required int hitPointsCurrent}) {
    final json = characterJson(id);
    json['pendingRest'] = null;
    json['hitPointsCurrent'] = hitPointsCurrent;
  }
}

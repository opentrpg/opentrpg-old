import 'dart:convert';

import 'package:opentrpg_dnd5e/characters/data/retraining_models.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';

import 'character_fakes_base.dart';
import 'character_fakes_change_json.dart';
import 'character_fakes_choice_json.dart';

mixin FakeChoicePlanOps on FakeCharactersBase {
  Map<String, dynamic>? originPlan;

  final List<List<Map<String, dynamic>>> originSaves = [];

  Object? originSaveError;
  final Map<String, Map<String, dynamic>> _originAnswers = {};

  OriginChoices _originPlanFor(String id) {
    final plan = jsonDecode(jsonEncode(originPlan ?? makeOriginChoicesJson(const [])));
    final choices = [
      for (final c in (plan['choices'] as List))
        {
          ...(c as Map<String, dynamic>),
          if (_originAnswers[c['key']] != null) ..._originAnswers[c['key']]!,
        },
    ];
    return OriginChoices.fromJson({
      ...(plan as Map<String, dynamic>),
      'characterId': id,
      'choices': choices,
    });
  }

  @override
  Future<OriginChoices> originChoices(String id) async {
    failIfConfigured();
    characterJson(id);
    return _originPlanFor(id);
  }

  @override
  Future<OriginChoices> saveOriginChoices(String id, List<LevelUpChoiceAnswer> answers) async {
    failIfConfigured();
    originSaves.add([
      for (final a in answers) jsonDecode(jsonEncode(a.toJson())) as Map<String, dynamic>,
    ]);
    if (originSaveError != null) throw originSaveError!;
    for (final a in answers) {
      _originAnswers[a.key] = {
        'selected': [
          for (final i in a.selected) {'index': i, 'name': i},
        ],
        'feat': a.feat == null ? null : {'index': a.feat, 'name': a.feat},
        'ability': a.ability,
      };
    }
    return _originPlanFor(id);
  }

  final Map<String, Map<String, dynamic>> retrainPlans = {};

  final List<Map<String, dynamic>> retrains = [];

  @override
  Future<Retraining> retraining(String id) async {
    failIfConfigured();
    return Retraining.fromJson(
      jsonDecode(jsonEncode(retrainPlans[id] ?? const {'choices': <Object>[]}))
          as Map<String, dynamic>,
    );
  }

  @override
  Future<SheetSaveResult> retrain(
    String id, {
    required String choiceId,
    Map<String, int>? asi,
    String? feat,
    String? ability,
  }) async {
    failIfConfigured();
    final body = {'choiceId': choiceId, 'asi': ?asi, 'feat': ?feat, 'ability': ?ability};
    retrains.add(body);
    if (!isDm && characterJson(id)['status'] == 'Active') {
      final request = makeChangeRequest(
        id: 'cr${requests.length + 1}',
        requestedByUserId: currentUserId,
        type: 'RetrainChoice',
        payload: body,
      );
      requests.add(request);
      return PendingApproval(request);
    }
    return Saved(await get(id));
  }

  final Map<String, Map<String, dynamic>> invalidPlans = {};

  final List<List<Map<String, dynamic>>> invalidReplacements = [];

  @override
  Future<InvalidChoices> invalidChoices(String id) async {
    failIfConfigured();
    final json = invalidPlans[id];
    if (json == null) return InvalidChoices(characterId: id);
    return InvalidChoices.fromJson(jsonDecode(jsonEncode(json)) as Map<String, dynamic>);
  }

  @override
  Future<CharacterDetail> replaceInvalidChoices(
    String id,
    List<LevelUpChoiceAnswer> answers,
  ) async {
    failIfConfigured();
    invalidReplacements.add([
      for (final a in answers) jsonDecode(jsonEncode(a.toJson())) as Map<String, dynamic>,
    ]);
    characterJson(id)['invalidChoices'] = <Object>[];
    invalidPlans.remove(id);
    return get(id);
  }

  final List<(String, String)> acknowledgedNotices = [];

  @override
  Future<CharacterDetail> acknowledgeContentNotice(String id, String type, String index) async {
    failIfConfigured();
    acknowledgedNotices.add((type, index));
    final json = characterJson(id);
    json['invalidChoices'] = [
      for (final i in json['invalidChoices'] as List? ?? const [])
        if (!(i['setId'] == type && (i['item'] as Map)['index'] == index)) i,
    ];
    return get(id);
  }
}

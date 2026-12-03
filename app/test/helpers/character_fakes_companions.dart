import 'package:opentrpg_dnd5e/characters/models.dart';

import 'character_fakes_base.dart';
import 'character_fakes_change_json.dart';
import 'character_fakes_companion_json.dart';

mixin FakeCompanionOps on FakeCharactersBase {
  final List<({String beastIndex, String name})> companionChoices = [];
  final List<({int? delta, int? current})> companionHpCalls = [];
  final List<String> companionDeletes = [];

  final List<String> companionIdCalls = [];
  final List<({String beastIndex, String name})> companionAdds = [];
  final List<({String? ability, String? archetype, int? hitDiceRolled})> companionChoiceDetails =
      [];
  final List<Map<String, int>> companionImprovements = [];

  Map<String, dynamic> _companion(String id, String? companionId) {
    final json = characterJson(id);
    if (companionId == null) return json['companion'] as Map<String, dynamic>;
    companionIdCalls.add(companionId);
    final list = (json['companions'] as List?)?.cast<Map<String, dynamic>>() ?? const [];
    return list.firstWhere(
      (c) => c['id'] == companionId,
      orElse: () => json['companion'] as Map<String, dynamic>,
    );
  }

  @override
  Future<SheetSaveResult> setCompanion(
    String id, {
    required String beastIndex,
    required String name,
    String? companionId,
    String? ability,
    String? archetype,
    int? hitDiceRolled,
  }) async {
    failIfConfigured();
    companionChoices.add((beastIndex: beastIndex, name: name));
    companionChoiceDetails.add((
      ability: ability,
      archetype: archetype,
      hitDiceRolled: hitDiceRolled,
    ));
    final json = characterJson(id);
    final existing = companionId == null
        ? json['companion'] as Map<String, dynamic>?
        : _companion(id, companionId);
    if (existing != null && existing['beastIndex'] != beastIndex && !isDm) {
      final request = makeChangeRequest(
        id: 'cr${requests.length + 1}',
        requestedByUserId: currentUserId,
        type: 'Companion',
        payload: {'beastIndex': beastIndex, 'name': name},
      );
      requests.add(request);
      return PendingApproval(request);
    }
    if (companionId != null && existing != null) {
      existing
        ..['beastIndex'] = beastIndex
        ..['name'] = name;
    } else {
      json['companion'] = makeCompanionJson(beastIndex: beastIndex, name: name);
    }
    json['companionPending'] = false;
    return Saved(await get(id));
  }

  @override
  Future<CharacterDetail> addCompanion(
    String id, {
    required String beastIndex,
    required String name,
    String? ability,
    String? archetype,
  }) async {
    failIfConfigured();
    companionAdds.add((beastIndex: beastIndex, name: name));
    companionChoiceDetails.add((ability: ability, archetype: archetype, hitDiceRolled: null));
    final json = characterJson(id);
    final list = [
      ...((json['companions'] as List?) ??
          [if (json['companion'] case final Map<String, dynamic> one) one]),
    ];
    list.add({
      ...makeCompanionJson(beastIndex: beastIndex, name: name),
      'id': 'cp${list.length + 1}',
    });
    json['companions'] = list;
    json['companion'] = list.first;
    json['companionPending'] = false;
    return get(id);
  }

  @override
  Future<CharacterDetail> setCompanionImprovements(
    String id,
    String companionId,
    Map<String, int> bonuses,
  ) async {
    failIfConfigured();
    companionImprovements.add(bonuses);
    _companion(id, companionId)['abilityBonuses'] = bonuses;
    return get(id);
  }

  @override
  Future<CharacterDetail> trackCompanionHp(
    String id, {
    int? delta,
    int? current,
    String? companionId,
  }) async {
    failIfConfigured();
    companionHpCalls.add((delta: delta, current: current));
    final companion = _companion(id, companionId);
    final max = companion['hitPointsMax'] as int;
    companion['hitPointsCurrent'] =
        current ?? ((companion['hitPointsCurrent'] as int) + delta!).clamp(0, max);
    return get(id);
  }

  @override
  Future<void> deleteCompanion(String id, {String? companionId}) async {
    failIfConfigured();
    companionDeletes.add(id);
    final json = characterJson(id);
    if (companionId != null && json['companions'] is List) {
      companionIdCalls.add(companionId);
      final list = [
        for (final c in (json['companions'] as List).cast<Map<String, dynamic>>())
          if (c['id'] != companionId) c,
      ];
      json['companions'] = list;
      if (list.isEmpty) {
        json
          ..remove('companion')
          ..['companionPending'] = true;
      } else {
        json['companion'] = list.first;
      }
      return;
    }
    json
      ..remove('companion')
      ..['companionPending'] = true;
  }
}

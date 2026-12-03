import 'package:opentrpg_dnd5e/characters/models.dart';

import 'character_fakes_base.dart';
import 'character_fakes_change_json.dart';

mixin FakeDamageEnhancementOps on FakeCharactersBase {
  final List<int> damageCalls = [];

  int? nextConcentrationDc;
  bool nextConcentrationEnded = false;

  @override
  Future<DamageResult> applyDamage(String id, int amount) async {
    failIfConfigured();
    damageCalls.add(amount);
    final json = characterJson(id);
    var temp = json['temporaryHitPoints'] as int? ?? 0;
    var hp = json['hitPointsCurrent'] as int? ?? 0;
    final concentrating = json['concentratingOnSpellIndex'] as String?;
    var rest = amount;
    final absorbed = rest < temp ? rest : temp;
    temp -= absorbed;
    rest -= absorbed;
    hp = (hp - rest).clamp(0, 9999);
    json['temporaryHitPoints'] = temp;
    json['hitPointsCurrent'] = hp;
    if (nextConcentrationEnded) json['concentratingOnSpellIndex'] = null;
    final outcome = DamageOutcome(
      characterId: id,
      damage: amount,
      hitPointsCurrent: hp,
      concentratingOn: concentrating,
      concentrationCheckDc: concentrating == null ? null : nextConcentrationDc,
      concentrationEnded: concentrating != null && nextConcentrationEnded,
    );
    return DamageResult(character: await get(id), outcome: outcome);
  }

  final List<({String resourceId, List<int> values})> rollSaves = [];

  @override
  Future<CharacterDetail> saveResourceRolls(String id, String resourceId, List<int> values) async {
    failIfConfigured();
    rollSaves.add((resourceId: resourceId, values: values));
    final json = characterJson(id);
    void update(List<dynamic> resources) {
      for (final r in resources) {
        if ((r as Map)['id'] == resourceId) {
          r['rolls'] = values;
          r['rollsPending'] = false;
        }
      }
    }

    update(json['resources'] as List? ?? const []);
    update((json['combat'] as Map?)?['resources'] as List? ?? const []);
    final anyPending = [
      ...(json['resources'] as List? ?? const []),
      ...((json['combat'] as Map?)?['resources'] as List? ?? const []),
    ].any((r) => (r as Map)['rollsPending'] == true);
    json['restRollsPending'] = anyPending;
    return get(id);
  }

  final List<({String itemId, List<String> options})> enhancementCalls = [];

  @override
  Future<SheetSaveResult> setItemEnhancements(
    String id,
    String itemId,
    List<String> options,
  ) async {
    failIfConfigured();
    enhancementCalls.add((itemId: itemId, options: options));
    final json = characterJson(id);
    final feature = json['itemEnhancementFeature'] as Map<String, dynamic>?;
    if (feature == null && !isDm) {
      final request = makeChangeRequest(
        id: 'cr${requests.length + 1}',
        requestedByUserId: currentUserId,
        type: 'ItemEnhancement',
        payload: {'itemId': itemId, 'itemName': itemId, 'options': options},
      );
      requests.add(request);
      return PendingApproval(request);
    }
    final names = {
      for (final o in (feature?['options'] as List? ?? const []).cast<Map<String, dynamic>>())
        o['index']: o['name'],
    };
    final list = [
      for (final e in (json['itemEnhancements'] as List? ?? const []).cast<Map<String, dynamic>>())
        if (e['itemId'] != itemId) e,
      if (options.isNotEmpty)
        {
          'itemId': itemId,
          'itemName': itemId,
          'options': [
            for (final o in options) {'index': o, 'name': names[o] ?? o},
          ],
          'properties': <String>[],
          'breakdowns': <String, dynamic>{},
        },
    ];
    json['itemEnhancements'] = list;
    return Saved(await get(id));
  }
}

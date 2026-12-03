import 'package:opentrpg_core/core/realtime/character_delta.dart';

class Dnd5eDeltaPatch implements CharacterDeltaPatch {
  const Dnd5eDeltaPatch();

  static const _used = 'used';

  @override
  Map<String, dynamic>? line(Map<String, dynamic> raw, CharacterDelta delta) {
    if (raw['hitPointsCurrent'] != null && !delta.isFull) return null;
    final line = copyJson(raw);
    _replace(line, delta, 'version');
    if (line['hitPointsCurrent'] != null) _copy(line, delta, 'hitPointsCurrent');
    return line;
  }

  Map<String, dynamic>? partyMember(Map<String, dynamic> raw, CharacterDelta delta) {
    if (!delta.isFull) return null;
    final member = copyJson(raw);
    _replace(member, delta, 'version');
    _copy(member, delta, 'hitPointsCurrent');
    _copy(member, delta, 'temporaryHitPoints');
    return member;
  }

  @override
  Map<String, dynamic>? detail(Map<String, dynamic> raw, CharacterDelta delta) {
    if (!delta.isFull) return null;
    final detail = copyJson(raw);
    _replace(detail, delta, 'version');
    _replace(detail, delta, 'updatedAt');
    _copy(detail, delta, 'hitPointsCurrent');
    _copy(detail, delta, 'temporaryHitPoints');
    for (final change in _objects(delta.values['resources'])) {
      _resource(detail, change['id'], change[_used] as int);
    }
    return detail;
  }

  void _resource(Map<String, dynamic> detail, Object? id, int used) {
    final combat = detail['combat'] is Map ? detail['combat'] as Map : const {};
    for (final entry in [..._objects(detail['resources']), ..._objects(combat['resources'])]) {
      if (entry['id'] == id) entry[_used] = used;
    }
    final resources = _objects(detail['resources']).toList();
    final resource = resources.where((r) => r['id'] == id).firstOrNull;
    if (resource == null) return;
    _uses(detail['features'], 'index', 'feature', resources, resource);
    _uses(detail['feats'], 'index', 'feat', resources, resource);
    _uses(combat['counterActions'], 'key', 'counterAction', resources, resource);
    _panels(combat['panels'], resources, resource);
    _onceSinceLongRest(combat['onceSinceLongRest'], resource);
  }

  void _uses(Object? elements, String idKey, String kind, List<Map> resources, Map resource) {
    for (final element in _objects(elements)) {
      final match = resources
          .where(
            (r) =>
                r['sourceKind'] == kind &&
                r['sourceIndex'] == element[idKey] &&
                _number(r['max']) > 0,
          )
          .firstOrNull;
      final uses = element['uses'];
      if (uses is Map && identical(match, resource)) {
        final max = _number(resource['max']);
        uses['current'] = (max - _number(resource[_used])).clamp(0, max < 0 ? 0 : max);
      }
    }
  }

  void _panels(Object? panels, List<Map> resources, Map resource) {
    Map? auto(Object? key) => key == null
        ? null
        : resources.where((r) => r['isAuto'] == true && r['key'] == key).firstOrNull;
    for (final row in _objects(panels).expand((p) => _objects(p['rows']))) {
      final uses = row['uses'];
      if (uses is Map && identical(auto(row['resource']), resource)) {
        uses[_used] = _number(resource[_used]);
      }
      final cost = row['cost'];
      final costUses = row['costUses'];
      if (cost is Map && costUses is Map && identical(auto(cost['resource']), resource)) {
        costUses[_used] = _number(resource[_used]);
        row['available'] =
            _number(resource['max']) - _number(resource[_used]) >= _number(cost['amount']);
      }
    }
  }

  void _onceSinceLongRest(Object? entries, Map resource) {
    final key = resource['key'];
    if (key is! String || resource['recharge'] != 'LongRest' || _number(resource['max']) != 1) {
      return;
    }
    for (final entry in _objects(entries).where((e) => e['key'] == key)) {
      entry[_used] = _number(resource[_used]) >= 1;
    }
  }

  static Iterable<Map> _objects(Object? value) => value is List ? value.whereType<Map>() : const [];

  static int _number(Object? value) => value is int ? value : 0;

  static void _copy(Map<String, dynamic> target, CharacterDelta delta, String key) {
    final value = delta.values[key];
    if (value != null) target[key] = value;
  }

  static void _replace(Map<String, dynamic> target, CharacterDelta delta, String key) {
    if (target.containsKey(key)) _copy(target, delta, key);
  }
}

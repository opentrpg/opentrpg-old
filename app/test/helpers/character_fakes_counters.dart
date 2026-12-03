import 'package:opentrpg_dnd5e/characters/models.dart';

import 'character_fakes_base.dart';

mixin FakeCounterOps on FakeCharactersBase {
  final List<({String key, int value})> counterSets = [];
  final List<({CounterEvent on, int amount})> counterEvents = [];
  final List<({String key, int? value})> counterActionRuns = [];

  @override
  Future<CharacterDetail> setCounter(String id, String key, int value) async {
    failIfConfigured();
    counterSets.add((key: key, value: value));
    _change(id, (counter) => counter['key'] == key ? value : null);
    return get(id);
  }

  @override
  Future<CharacterDetail> addCounterEvent(String id, CounterEvent on, int amount) async {
    failIfConfigured();
    counterEvents.add((on: on, amount: amount));
    _change(
      id,
      (counter) => (counter['sources'] as List).contains(on.apiValue)
          ? (counter['value'] as int) + amount
          : null,
    );
    return get(id);
  }

  @override
  Future<CounterActionResult> runCounterAction(String id, String key, {int? value}) async {
    failIfConfigured();
    counterActionRuns.add((key: key, value: value));
    var counter = '';
    var added = 0;
    var total = 0;
    changeCombat(id, (combat) {
      final action = (combat['counterActions'] as List).cast<Map<String, dynamic>>().firstWhere(
        (a) => a['key'] == key,
      );
      counter = action['counter'] as String;
      added = value ?? action['min'] as int;
      if (action['uses'] case final Map<String, dynamic> uses) {
        uses['current'] = (uses['current'] as int) - 1;
      }
    });
    _change(id, (c) {
      if (c['key'] != counter) return null;
      total = ((c['value'] as int) + added).clamp(0, c['max'] as int);
      return total;
    });
    return CounterActionResult(
      key: key,
      counter: counter,
      value: added,
      total: total,
      dice: '',
      character: await get(id),
    );
  }

  void _change(String id, int? Function(Map<String, dynamic> counter) next) =>
      changeCombat(id, (combat) {
        for (final counter in (combat['counters'] as List? ?? const [])) {
          final value = next(counter as Map<String, dynamic>);
          if (value != null) counter['value'] = value;
        }
      });
}

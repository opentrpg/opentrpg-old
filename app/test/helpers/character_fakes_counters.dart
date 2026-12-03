import 'package:opentrpg_dnd5e/characters/models.dart';

import 'character_fakes_base.dart';

mixin FakeCounterOps on FakeCharactersBase {
  final List<({String key, int value})> counterSets = [];
  final List<({CounterEvent on, int amount})> counterEvents = [];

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

  void _change(String id, int? Function(Map<String, dynamic> counter) next) =>
      changeCombat(id, (combat) {
        for (final counter in (combat['counters'] as List? ?? const [])) {
          final value = next(counter as Map<String, dynamic>);
          if (value != null) counter['value'] = value;
        }
      });
}

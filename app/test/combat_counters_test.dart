import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Page;
import 'package:opentrpg_dnd5e/characters/models.dart';

import 'combat_fixtures.dart';
import 'helpers/character_fakes.dart';
import 'helpers/combat_tabs.dart';

Map<String, dynamic> _counter({int value = 25, List<String>? sources}) => {
  'key': 'reserva-ejemplo',
  'name': 'Reserva de ejemplo',
  'value': value,
  'max': 100,
  'sources': sources ?? ['DamageTaken', 'DamageDealt', 'DamagePrevented'],
  'reset': {
    'idleRounds': 10,
    'on': ['ShortRest'],
  },
  'thresholds': [
    {'at': 10, 'until': 50, 'label': 'Despertar', 'active': value >= 10 && value < 50},
    {'at': 20, 'active': value >= 20},
    {'at': 50, 'label': 'Cumbre', 'active': value >= 50},
  ],
};

FakeCharactersRepository _repo({Map<String, dynamic>? counter}) => repoCombat(
  combat: {
    ...makeCombatJson(),
    'counters': [?counter],
  },
);

void main() {
  test('a counter reads its value, sources, reset and active rows', () {
    final counter = CharacterCounter.fromJson(_counter());
    expect((counter.value, counter.cap, counter.idleRounds), (25, 100, 10));
    expect(counter.sources, CounterEvent.values);
    expect(counter.resetOn, [Recharge.shortRest]);
    expect(counter.activeLabels, ['Despertar']);
    expect(CharacterCounter.fromJson({'key': 'k', 'name': 'K'}).cap, 999);
  });

  testWidgets('the counter row shows marks and labels and sets the value', (tester) async {
    final repo = _repo(counter: _counter());
    await pumpCombat(tester, characters: repo);
    await openCombatSection(tester, 'resources');

    expect(find.text('25 / 100'), findsOneWidget);
    expect(find.text('Counts damage taken · damage dealt · damage prevented'), findsOneWidget);
    expect(find.text('Active: Despertar'), findsOneWidget);
    expect(find.text('Resets: Short rest · after 10 rounds without events'), findsOneWidget);
    expect(find.byKey(const Key('counter-reserva-ejemplo-mark-50')), findsOneWidget);

    await tapCombat(tester, 'counter-reserva-ejemplo-plus');
    await tapCombat(tester, 'counter-reserva-ejemplo-minus');
    await tapCombat(tester, 'counter-reserva-ejemplo-set');
    await tester.enterText(find.byKey(const Key('number-field')), '60');
    await tapCombat(tester, 'number-confirm');

    expect(repo.counterSets.map((s) => s.value), [26, 25, 60]);
    expect(find.text('60 / 100'), findsOneWidget);
  });

  testWidgets('a damage roll can be added to the counters that count damage dealt', (tester) async {
    final repo = _repo(counter: _counter());
    await pumpCombat(tester, characters: repo, face: 4);

    expect(find.byKey(const Key('attack-0-counter-add')), findsNothing);
    await tapCombat(tester, 'attack-damage-0');
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.text('Add 7 to Reserva de ejemplo'), findsOneWidget);
    await tapCombat(tester, 'attack-0-counter-add');

    expect(repo.counterEvents.single, (on: CounterEvent.damageDealt, amount: 7));
    expect(find.byKey(const Key('attack-0-counter-add')), findsNothing);
  });

  testWidgets('the prevented field adds damage prevented', (tester) async {
    final repo = _repo(counter: _counter());
    await pumpCombat(tester, characters: repo);
    await tester.enterText(find.byKey(const Key('hp-prevented')), '6');
    await tapCombat(tester, 'hp-prevented-add');
    expect(repo.counterEvents.single, (on: CounterEvent.damagePrevented, amount: 6));
  });

  testWidgets('without listeners there is no prevented field and no add button', (tester) async {
    final other = _repo(counter: _counter(sources: ['DamageTaken']));
    await pumpCombat(tester, characters: other);
    expect(find.byKey(const Key('hp-prevented')), findsNothing);
    await tapCombat(tester, 'attack-damage-0');
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('attack-0-counter-add')), findsNothing);
  });
}

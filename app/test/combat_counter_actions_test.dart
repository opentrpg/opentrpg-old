import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Page;
import 'package:opentrpg_dnd5e/characters/models.dart';

import 'combat_fixtures.dart';
import 'helpers/character_fakes.dart';
import 'helpers/combat_tabs.dart';

const _counter = {
  'key': 'brio-ejemplo',
  'name': 'Brío de ejemplo',
  'value': 5,
  'max': 20,
  'sources': ['DamageTaken'],
  'reset': {'on': <String>[]},
  'thresholds': [
    {'at': 10, 'active': false},
  ],
};

Map<String, dynamic> _strike({int current = 1}) => {
  'key': 'golpe-ejemplo',
  'name': 'Golpe de ejemplo',
  'counter': 'brio-ejemplo',
  'add': '4d6',
  'expr': '4d6',
  'min': 4,
  'max': 24,
  'timing': 'BonusAction',
  'resource': 'counterAction.golpe-ejemplo',
  'uses': {'current': current, 'max': 1, 'recharge': 'ShortRest'},
};

const _calm = {
  'key': 'calma-ejemplo',
  'name': 'Calma de ejemplo',
  'counter': 'brio-ejemplo',
  'add': '2',
  'expr': '2',
  'min': 2,
  'max': 2,
  'timing': 'Free',
};

FakeCharactersRepository _repo({Map<String, dynamic>? strike}) => repoCombat(
  combat: {
    ...makeCombatJson(),
    'counters': [_counter],
    'counterActions': [strike ?? _strike(), _calm],
  },
);

void main() {
  test('a counter action reads its range, timing and uses', () {
    final action = CounterAction.fromJson(_strike());
    expect((action.expr, action.min, action.max, action.needsRoll), ('4d6', 4, 24, true));
    expect(action.timing, CounterActionTiming.bonusAction);
    expect((action.uses!.current, action.uses!.max, action.exhausted), (1, 1, false));
    expect(CounterAction.fromJson(_calm).needsRoll, isFalse);
  });

  testWidgets('the counter row shows its actions with timing and uses', (tester) async {
    await pumpCombat(tester, characters: _repo());
    await openCombatSection(tester, 'resources');

    expect(find.text('Golpe de ejemplo · Bonus action · 1/1 uses'), findsOneWidget);
    expect(find.text('Calma de ejemplo · Free'), findsOneWidget);
  });

  testWidgets('tapping an action with dice rolls it and sends the total', (tester) async {
    final repo = _repo();
    await pumpCombat(tester, characters: repo, face: 4);
    await openCombatSection(tester, 'resources');

    await tapCombat(tester, 'counter-action-golpe-ejemplo');

    expect(repo.counterActionRuns.single, (key: 'golpe-ejemplo', value: 16));
    expect(find.text('Golpe de ejemplo: +16 to Brío de ejemplo (20)'), findsOneWidget);
    expect(find.text('20 / 20'), findsOneWidget);
    expect(find.text('Golpe de ejemplo · Bonus action · 0/1 uses'), findsOneWidget);
  });

  testWidgets('a fixed action sends no value and a spent one is disabled', (tester) async {
    final repo = _repo(strike: _strike(current: 0));
    await pumpCombat(tester, characters: repo);
    await openCombatSection(tester, 'resources');

    await tapCombat(tester, 'counter-action-calma-ejemplo');
    final strike = tester.widget<FilledButton>(
      find.byKey(const Key('counter-action-golpe-ejemplo')),
    );

    expect(repo.counterActionRuns.single, (key: 'calma-ejemplo', value: null));
    expect(find.text('7 / 20'), findsOneWidget);
    expect(strike.onPressed, isNull);
  });
}

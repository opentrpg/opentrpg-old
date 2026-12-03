import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';

import 'helpers/character_fakes.dart';
import 'helpers/combat_tabs.dart';

import 'combat_fixtures.dart';

void main() {
  group('resource formulas', () {
    final resources = [
      {
        'id': 'r1',
        'key': 'dado-ejemplo',
        'name': 'Dado de ejemplo',
        'max': 3,
        'used': 0,
        'recharge': 'ShortRest',
        'isAuto': true,
        'dice': '1d8+3',
        'regain': 'Half',
        'diceBreakdown': {
          'text': '1d8+3',
          'parts': [
            {'label': 'Table by classLevel (5)', 'text': '1d8'},
            {'label': 'Strength', 'text': '3'},
          ],
        },
      },
      {
        'id': 'r2',
        'key': 'toque-ejemplo',
        'name': 'Toque de ejemplo',
        'max': 25,
        'used': 5,
        'recharge': 'LongRest',
        'isAuto': true,
        'regain': '1d6',
        'spend': {'max': 15, 'onMiss': 'Keep'},
      },
    ];

    testWidgets('the server dice text is rolled as is and its breakdown and regain are shown', (
      tester,
    ) async {
      final repo = repoCombat(combat: makeCombatJson(resources: resources));
      await pumpCombat(tester, characters: repo, face: 5);
      await openCombatSection(tester, 'resources');

      expect(find.text('Roll 1d8+3'), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('resource-r1-dice'))).data,
        '1d8+3 = 1d8 (Table by classLevel (5)) + 3 (Strength)',
      );
      expect(find.textContaining('recovers half'), findsOneWidget);
      expect(find.textContaining('recovers 1d6'), findsOneWidget);
      expect(find.byKey(const Key('resource-r2-roll')), findsNothing);

      await tapCombat(tester, 'resource-r1-roll');
      expect(repo.resourceSpends, [(id: 'r1', amount: 1)]);
      expect(tester.widget<Text>(find.byKey(const Key('dice-result-total'))).data, '8');
    });

    testWidgets('a variable spend is capped, a miss keeps the points and a hit spends them', (
      tester,
    ) async {
      final repo = repoCombat(combat: makeCombatJson(resources: resources));
      await pumpCombat(tester, characters: repo);
      await openCombatSection(tester, 'resources');

      await tapCombat(tester, 'resource-r2-spend');
      expect(find.text('Points to spend (1 to 15)'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('number-field')), '16');
      await tapCombat(tester, 'resource-spend-confirm');
      expect(find.text('Enter a number between 1 and 15.'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('number-field')), '7');
      await tapCombat(tester, 'resource-spend-miss');
      expect(repo.resourceSpends, isEmpty);
      expect(find.text('Miss: Toque de ejemplo keeps its points.'), findsOneWidget);

      await tapCombat(tester, 'resource-r2-spend');
      await tester.enterText(find.byKey(const Key('number-field')), '7');
      await tapCombat(tester, 'resource-spend-confirm');
      expect(repo.resourceSpends, [(id: 'r2', amount: 7)]);
      expect(tester.widget<Text>(find.byKey(const Key('dice-result-total'))).data, '7');
    });
  });
}

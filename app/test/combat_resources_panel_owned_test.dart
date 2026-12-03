import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';

import 'class_panel_six_rows.dart' show wizardJson;
import 'combat_fixtures.dart';
import 'helpers/character_fakes.dart';
import 'helpers/combat_tabs.dart';

void main() {
  testWidgets('a resource a class panel block spends is not spent from Resources', (tester) async {
    final repo = FakeCharactersRepository(
      characters: [
        makeCharacterJson(
          status: 'Active',
          ownerUserId: 'u1',
          classes: [
            {'classIndex': 'wizard', 'className': 'Wizard', 'level': 4},
          ],
          combat: {
            ...makeCombatJson(
              resources: [
                {
                  'id': 'r1',
                  'key': 'arcane-recovery',
                  'name': 'Arcane Recovery',
                  'max': 1,
                  'used': 0,
                  'recharge': 'LongRest',
                  'isAuto': true,
                },
                {'id': 'r2', 'name': 'Wand', 'max': 3, 'used': 0, 'recharge': 'Dawn'},
              ],
            ),
            'panels': [wizardJson()],
          },
        ),
      ],
    );
    await pumpCombat(tester, characters: repo);
    await openCombatSection(tester, 'resources');

    expect(find.text('Spent from the class panel'), findsOneWidget);
    await tester.tap(find.byKey(const Key('resource-r1-pips')));
    await tester.pumpAndSettle();
    expect(repo.resourceSpends, isEmpty);
    await tester.tap(find.byKey(const Key('resource-r2-pips')));
    await tester.pumpAndSettle();
    expect(repo.resourceSpends, [(id: 'r2', amount: 1)]);
  });
}

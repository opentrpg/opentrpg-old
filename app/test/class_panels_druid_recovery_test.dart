import 'package:flutter/material.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';

import 'helpers/character_fakes.dart';
import 'helpers/combat_tabs.dart';
import 'class_panels_fixtures.dart';

void main() {
  group('druid: Natural Recovery', () {
    FakeCharactersRepository druid({Map<String, dynamic>? natural, bool used = false}) =>
        FakeCharactersRepository(
          characters: [
            makeCharacterJson(
              status: 'Active',
              classes: [
                {'classIndex': 'druid', 'className': 'Druid', 'level': 4},
              ],
              combat: makeCombatJson(
                spellSlots: [
                  {'level': 1, 'max': 4, 'used': 3},
                  {'level': 2, 'max': 3, 'used': 1},
                ],
                resources: [resourceClassPanels('d1', 'wild-shape', 'Wild Shape', 2)],
                classPanels: [
                  {
                    'classIndex': 'druid',
                    'level': 4,
                    'data': {
                      'naturalRecovery': natural ?? {'used': used, 'slotLevelsRecoverable': 2},
                    },
                  },
                ],
              ),
            ),
          ],
        );
    testWidgets('the panel uses the new endpoint with the chosen levels', (tester) async {
      final repo = druid();
      await pumpClassPanels(tester, characters: repo);
      await openCombatSection(tester, 'more');
      expect(find.byKey(const Key('druid-natural-recovery-card')), findsOneWidget);
      expect(enabledClassPanels(tester, 'natural-recovery'), isTrue);

      await tapClassPanels(tester, 'natural-recovery');
      expect(find.text('Recuperación natural'), findsWidgets);
      expect(find.text('Niveles seleccionados: 0 / 2'), findsOneWidget);
      await tapClassPanels(tester, 'arcane-level-1-plus');
      await tapClassPanels(tester, 'arcane-level-1-plus');
      await tapClassPanels(tester, 'arcane-confirm');

      expect(repo.classActions.single.action, 'natural-recovery');
      expect(repo.classActions.single.body, {
        'slotLevels': [1, 1],
      });
    });
    testWidgets('used stays disabled', (tester) async {
      await pumpClassPanels(tester, characters: druid(used: true));
      await openCombatSection(tester, 'more');
      expect(enabledClassPanels(tester, 'natural-recovery'), isFalse);
      expect(find.text('Recuperación natural (usada)'), findsOneWidget);
    });
    testWidgets('a druid without the feature (the server sends no data) does not see the card', (
      tester,
    ) async {
      final repo = repoClassPanels(
        'druid',
        4,
        resources: [resourceClassPanels('d1', 'wild-shape', 'Wild Shape', 2)],
      );
      await pumpClassPanels(tester, characters: repo);
      await openCombatSection(tester, 'more');
      expect(find.byKey(const Key('druid-natural-recovery-card')), findsNothing);
      expect(find.byKey(const Key('natural-recovery')), findsNothing);
    });
  });
}

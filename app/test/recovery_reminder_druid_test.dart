import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/character_fakes.dart';
import 'recovery_reminder_fixtures.dart';

void main() {
  group('Natural Recovery reminder', () {
    testWidgets('the Circle of the Land druid uses Natural Recovery', (tester) async {
      final repo = await pumpRecovery(
        tester,
        makeCharacterJson(
          status: 'Active',
          classes: const [
            {'classIndex': 'druid', 'className': 'Druid', 'level': 4},
          ],
          combat: makeCombatJson(
            spellSlots: [
              {'level': 1, 'max': 4, 'used': 3},
              {'level': 2, 'max': 3, 'used': 2},
            ],
            resources: const [],
            classPanels: [
              {
                'classIndex': 'druid',
                'level': 4,
                'data': {
                  'naturalRecovery': {'used': false, 'slotLevelsRecoverable': 2},
                },
              },
            ],
          ),
        ),
      );
      expect(find.text('¿Usar Recuperación natural?'), findsOneWidget);

      await tester.tap(find.text('Usar'));
      await tester.pumpAndSettle();
      expect(find.text('Recuperación natural'), findsOneWidget);
      expect(find.text('Levels selected: 0 / 2'), findsOneWidget);
      await tester.tap(find.byKey(const Key('arcane-level-2-plus')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('arcane-confirm')));
      await tester.pumpAndSettle();
      expect(repo.classActions.single.action, 'natural-recovery');
      expect(repo.classActions.single.body, {
        'slotLevels': [2],
      });
    });

    testWidgets('a druid with the recovery used does not remind', (tester) async {
      await pumpRecovery(
        tester,
        makeCharacterJson(
          status: 'Active',
          classes: const [
            {'classIndex': 'druid', 'className': 'Druid', 'level': 4},
          ],
          combat: makeCombatJson(
            spellSlots: [
              {'level': 1, 'max': 4, 'used': 3},
            ],
            classPanels: [
              {
                'classIndex': 'druid',
                'level': 4,
                'data': {
                  'naturalRecovery': {'used': true, 'slotLevelsRecoverable': 2},
                },
              },
            ],
          ),
        ),
      );
      expect(find.byKey(const Key('recovery-reminder')), findsNothing);
    });
  });
}

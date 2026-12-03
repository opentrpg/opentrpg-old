import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/character_fakes.dart';
import 'recovery_reminder_fixtures.dart';

void main() {
  group('Arcane Recovery reminder', () {
    testWidgets('with uses left it reminds and opens the slot picker', (tester) async {
      final repo = await pumpRecovery(
        tester,
        wizardJsonRecovery(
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
          ],
        ),
      );
      expect(find.byKey(const Key('recovery-reminder')), findsOneWidget);
      expect(find.text('¿Usar Recuperación arcana?'), findsOneWidget);

      await tester.tap(find.text('Usar'));
      await tester.pumpAndSettle();
      expect(find.text('Levels selected: 0 / 2'), findsOneWidget);
      await tester.tap(find.byKey(const Key('arcane-level-2-plus')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('arcane-confirm')));
      await tester.pumpAndSettle();
      expect(repo.classActions.single.action, 'arcane-recovery');
      expect(repo.classActions.single.body, {
        'slotLevels': [2],
      });
    });

    testWidgets('without the resource (panel without Arcane Recovery) it does not remind', (
      tester,
    ) async {
      await pumpRecovery(
        tester,
        makeCharacterJson(
          status: 'Active',
          combat: makeCombatJson(
            spellSlots: [
              {'level': 1, 'max': 4, 'used': 3},
            ],
          ),
        ),
      );
      expect(find.byKey(const Key('recovery-reminder')), findsNothing);
    });

    testWidgets('with the resource spent it does not remind', (tester) async {
      await pumpRecovery(
        tester,
        wizardJsonRecovery(
          resources: [
            {
              'id': 'r1',
              'key': 'arcane-recovery',
              'name': 'Arcane Recovery',
              'max': 1,
              'used': 1,
              'recharge': 'LongRest',
              'isAuto': true,
            },
          ],
        ),
      );
      expect(find.byKey(const Key('recovery-reminder')), findsNothing);
    });
  });
}

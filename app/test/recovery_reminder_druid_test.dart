import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'class_panel_renderer_fixtures.dart' show druidJson;
import 'combat_server_panels_fixtures.dart';
import 'helpers/character_fakes.dart';
import 'recovery_reminder_fixtures.dart';

Map<String, dynamic> _druid({bool recovery = true, List<Map<String, dynamic>>? slots}) =>
    makeCharacterJson(
      status: 'Active',
      classes: druidClasses,
      combat: {
        ...makeCombatJson(
          spellSlots:
              slots ??
              [
                {'level': 1, 'max': 4, 'used': 3},
                {'level': 2, 'max': 3, 'used': 2},
              ],
          resources: const [],
        ),
        'panels': [druidJson(recovery: recovery)],
      },
    );

void main() {
  group('Natural Recovery reminder', () {
    testWidgets('the Circle of the Land druid uses Natural Recovery', (tester) async {
      final json = _druid();
      final repo = await pumpRecovery(
        tester,
        json,
        repository: RunPanelsRepository(characters: [json]),
      );
      expect(find.text('Use Natural Recovery?'), findsOneWidget);

      await tester.tap(find.text('Use'));
      await tester.pumpAndSettle();
      expect(find.text('Natural Recovery'), findsOneWidget);
      expect(find.text('Levels selected: 0 / 2'), findsOneWidget);
      await tester.tap(find.byKey(const Key('arcane-level-2-plus')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('arcane-confirm')));
      await tester.pumpAndSettle();
      final run = (repo as RunPanelsRepository).runs.single;
      expect((run.classIndex, run.row), ('druid', 'natural-recovery'));
      expect(run.params, {
        'slotLevels': [2],
      });
    });

    testWidgets('a druid whose recovery is not available does not remind', (tester) async {
      await pumpRecovery(tester, _druid(recovery: false));
      expect(find.byKey(const Key('recovery-reminder')), findsNothing);
    });

    testWidgets('a druid with no spent slots does not remind', (tester) async {
      await pumpRecovery(
        tester,
        _druid(
          slots: [
            {'level': 1, 'max': 4, 'used': 0},
          ],
        ),
      );
      expect(find.byKey(const Key('recovery-reminder')), findsNothing);
    });
  });
}

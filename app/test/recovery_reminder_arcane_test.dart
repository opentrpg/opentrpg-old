import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'class_panel_renderer_fixtures.dart' show wizardJson;
import 'combat_server_panels_fixtures.dart';
import 'helpers/character_fakes.dart';
import 'recovery_reminder_fixtures.dart';

Map<String, dynamic> _wizard({bool recovery = true}) => makeCharacterJson(
  status: 'Active',
  classes: const [
    {'classIndex': 'wizard', 'className': 'Wizard', 'level': 4},
  ],
  combat: combatWithPanels([wizardJson(recovery: recovery)])
    ..['spellSlots'] = [
      {'level': 1, 'max': 4, 'used': 3},
      {'level': 2, 'max': 3, 'used': 1},
    ],
);

void main() {
  group('Arcane Recovery reminder', () {
    testWidgets('with the server row available it reminds and posts the levels', (tester) async {
      final json = _wizard();
      final repo = await pumpRecovery(
        tester,
        json,
        repository: RunPanelsRepository(characters: [json]),
      );
      expect(find.byKey(const Key('recovery-reminder')), findsOneWidget);
      expect(find.text('Use Arcane Recovery?'), findsOneWidget);

      await tester.tap(find.text('Use'));
      await tester.pumpAndSettle();
      expect(find.text('Levels selected: 0 / 2'), findsOneWidget);
      await tester.tap(find.byKey(const Key('arcane-level-2-plus')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('arcane-confirm')));
      await tester.pumpAndSettle();
      final run = (repo as RunPanelsRepository).runs.single;
      expect((run.classIndex, run.row), ('wizard', 'arcane-recovery'));
      expect(run.params, {
        'slotLevels': [2],
      });
    });

    testWidgets('without a wizard server panel it does not remind', (tester) async {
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

    testWidgets('with the row unavailable it does not remind', (tester) async {
      await pumpRecovery(tester, _wizard(recovery: false));
      expect(find.byKey(const Key('recovery-reminder')), findsNothing);
    });
  });
}

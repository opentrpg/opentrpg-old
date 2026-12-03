import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';

import 'class_panel_renderer_fixtures.dart';

Map<String, Object?> _panel(List<Map<String, Object?>> rows) => panelJson('paladin', 5, rows);

void main() {
  group('spendSlotForDice', () {
    testWidgets('the dialog offers the slots with uses left and previews the dice', (tester) async {
      await pumpPanel(tester, paladinFullJson(), FakeRunner());
      await tester.tap(find.byKey(const Key('divine-smite-use')));
      await tester.pumpAndSettle();
      expect(find.text('Level 1 (2)'), findsOneWidget);
      expect(find.text('Level 2 (1)'), findsOneWidget);
      expect(find.textContaining('Level 3'), findsNothing);
      expect(find.text('Damage: 2d8'), findsOneWidget);
      await tester.tap(find.byKey(const Key('divine-smite-level-2')));
      await tester.pumpAndSettle();
      expect(find.text('Damage: 3d8'), findsOneWidget);
    });

    testWidgets('critical doubles the dice and the bonus dice add one die', (tester) async {
      await pumpPanel(tester, paladinFullJson(), FakeRunner());
      await tester.tap(find.byKey(const Key('divine-smite-use')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('divine-smite-level-2')));
      await tester.tap(find.byKey(const Key('divine-smite-bonus')));
      await tester.pumpAndSettle();
      expect(find.text('Damage: 4d8'), findsOneWidget);
      await tester.tap(find.byKey(const Key('divine-smite-critical')));
      await tester.pumpAndSettle();
      expect(find.text('Damage: 8d8'), findsOneWidget);
    });

    testWidgets('the cap of the effect limits the dice from the slot level', (tester) async {
      const slots = [SpellSlot(level: 5, max: 1, used: 0)];
      await pumpPanel(tester, paladinFullJson(), FakeRunner(), slots: slots);
      await tester.tap(find.byKey(const Key('divine-smite-use')));
      await tester.pumpAndSettle();
      expect(find.text('Damage: 5d8'), findsOneWidget);
    });

    testWidgets('confirming sends the slot level and rolls the damage', (tester) async {
      final runner = FakeRunner();
      await pumpPanel(tester, paladinFullJson(), runner);
      await tester.tap(find.byKey(const Key('divine-smite-use')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('divine-smite-level-2')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('divine-smite-confirm')));
      await tester.pumpAndSettle();
      expect(runner.calls.single.params, {'slotLevel': 2});
      expect(tester.widget<Text>(find.byKey(const Key('dice-result-total'))).data, '12');
    });

    testWidgets('cancelling runs nothing and no slots offers no confirm', (tester) async {
      final runner = FakeRunner();
      await pumpPanel(tester, paladinFullJson(), runner, slots: const []);
      await tester.tap(find.byKey(const Key('divine-smite-use')));
      await tester.pumpAndSettle();
      expect(find.text('You have no spell slots available.'), findsOneWidget);
      expect(find.byKey(const Key('divine-smite-confirm')), findsNothing);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(runner.calls, isEmpty);
    });
  });

  group('recoverSlots', () {
    testWidgets('the budget and the highest level come from the effect', (tester) async {
      final runner = FakeRunner();
      await pumpPanel(tester, druidJson(), runner);
      await tester.tap(find.byKey(const Key('natural-recovery-use')));
      await tester.pumpAndSettle();
      expect(find.text('Levels selected: 0 / 2'), findsOneWidget);
      await tester.tap(find.byKey(const Key('arcane-level-1-plus')));
      await tester.tap(find.byKey(const Key('arcane-level-1-plus')));
      await tester.pumpAndSettle();
      expect(
        tester.widget<IconButton>(find.byKey(const Key('arcane-level-2-plus'))).onPressed,
        isNull,
      );
      await tester.tap(find.byKey(const Key('arcane-confirm')));
      await tester.pumpAndSettle();
      expect(runner.calls.single.row.id, 'natural-recovery');
      expect(runner.calls.single.params, {
        'slotLevels': [1, 1],
      });
    });

    testWidgets('a lower maximum slot level hides the higher slots', (tester) async {
      final row = actionRowJson('natural-recovery', 'Natural Recovery', [
        recoveryEffect(budget: 3, maxSlotLevel: 1),
      ]);
      await pumpPanel(tester, _panel([row]), FakeRunner());
      await tester.tap(find.byKey(const Key('natural-recovery-use')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('arcane-level-1')), findsOneWidget);
      expect(find.byKey(const Key('arcane-level-2')), findsNothing);
    });

    testWidgets('an unavailable recovery stays disabled', (tester) async {
      final runner = FakeRunner();
      await pumpPanel(tester, druidJson(recovery: false), runner);
      await tester.tap(find.byKey(const Key('natural-recovery-use')), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('arcane-confirm')), findsNothing);
      expect(runner.calls, isEmpty);
    });
  });

  group('other choices', () {
    testWidgets('spend without an amount asks for it and sends params.amount', (tester) async {
      final runner = FakeRunner();
      final row = actionRowJson('burn', 'Burn', [
        effectJson('spend', {'resource': 'ki'}),
      ]);
      await pumpPanel(tester, _panel([row]), runner);
      await tester.tap(find.byKey(const Key('burn-use')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('number-field')), '3');
      await tester.tap(find.byKey(const Key('number-confirm')));
      await tester.pumpAndSettle();
      expect(runner.calls.single.params, {'amount': 3});
    });

    testWidgets('convert is not drawn yet and its button stays disabled', (tester) async {
      final runner = FakeRunner();
      final row = actionRowJson('create-slot', 'Create Slot', [
        effectJson('convert', {
          'from': 'sorcery-points',
          'to': 'slot',
          'table': {1: 2},
        }),
      ]);
      await pumpPanel(tester, _panel([row]), runner);
      await tester.tap(find.byKey(const Key('create-slot-use')), warnIfMissed: false);
      expect(runner.calls, isEmpty);
    });
  });
}

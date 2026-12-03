import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'encounter_fixtures.dart';

void main() {
  group('Combat screen', () {
    testWidgets('lists by initiative with attitude, kind and HP', (tester) async {
      await pumpEncounter(tester);

      final jefe = tester.getTopLeft(find.byKey(const Key('combatant-row-jefe')));
      final lobo = tester.getTopLeft(find.byKey(const Key('combatant-row-lobo')));
      expect(jefe.dy, lessThan(lobo.dy));
      expect(find.byKey(const Key('combatant-hp-jefe')), findsOneWidget);
      expect(find.text('14/21'), findsOneWidget);
      expect(find.textContaining('Enemy ·'), findsNWidgets(2));
      expect(filterCount('enemy'), '2');
      expect(find.text('JG'), findsOneWidget);
    });

    testWidgets('picking a combatant opens its sheet; "-7" and Enter apply damage and undo it', (
      tester,
    ) async {
      final repository = await pumpEncounter(tester);

      await tester.tap(find.byKey(const Key('combatant-row-jefe')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('sheet-name-jefe')), findsOneWidget);

      await tester.enterText(find.byKey(const Key('hp-change-field')), '-7');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(repository.hitPointCalls.single.single.delta, -7);
      expect(find.text('7/21'), findsOneWidget);
      expect(find.byKey(const Key('hp-last-change')), findsOneWidget);

      await tester.tap(find.byKey(const Key('hp-undo')));
      await tester.pumpAndSettle();

      expect(repository.hitPointCalls.last.single.setCurrent, 14);
      expect(find.text('14/21'), findsOneWidget);
      expect(find.byKey(const Key('hp-last-change')), findsNothing);
    });

    testWidgets('a number without sign asks for a button; Temporary keeps the higher', (
      tester,
    ) async {
      final repository = await pumpEncounter(tester);
      await tester.tap(find.byKey(const Key('combatant-row-lobo')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('hp-change-field')), '5');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(repository.hitPointCalls, isEmpty);
      expect(find.textContaining('-7 for damage'), findsOneWidget);

      await tester.tap(find.byKey(const Key('hp-temporary')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('hp-change-field')), '3');
      await tester.tap(find.byKey(const Key('hp-temporary')));
      await tester.pumpAndSettle();

      expect(find.text('+5 temp'), findsOneWidget);
      expect(find.byKey(const Key('sheet-temp-lobo')), findsOneWidget);
    });

    testWidgets('at 0 HP the monster is marked as dead', (tester) async {
      await pumpEncounter(tester);
      await tester.tap(find.byKey(const Key('combatant-row-lobo')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('hp-change-field')), '-99');
      await tester.tap(find.byKey(const Key('hp-damage')));
      await tester.pumpAndSettle();

      expect(find.text('0/11'), findsOneWidget);
      expect(find.byKey(const Key('combatant-down-lobo')), findsOneWidget);
    });

    testWidgets('Ctrl + click picks several and the damage goes to all of them', (tester) async {
      final repository = await pumpEncounter(tester);
      await tester.tap(find.byKey(const Key('combatant-row-jefe')));
      await tester.pumpAndSettle();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.tap(find.byKey(const Key('combatant-row-lobo')));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();

      expect(find.text('Hit point change for 2 combatants'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('hp-change-field')), '-3');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(repository.hitPointCalls.single.map((c) => c.combatantId), ['jefe', 'lobo']);
      expect(tester.widget<Text>(find.byKey(const Key('combatant-hp-jefe'))).data, '11/21');
      expect(tester.widget<Text>(find.byKey(const Key('combatant-hp-lobo'))).data, '1/11');
    });

    testWidgets('with several picked, the card shows the HP of each one', (tester) async {
      await pumpEncounter(tester);
      await tester.tap(find.byKey(const Key('combatant-row-jefe')));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.tap(find.byKey(const Key('combatant-row-lobo')));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();

      expect(tester.widget<Text>(find.byKey(const Key('multi-hp-jefe'))).data, '14/21');
      expect(tester.widget<Text>(find.byKey(const Key('multi-hp-lobo'))).data, '4/11');
    });

    testWidgets('Next turn marks whose turn it is and the round', (tester) async {
      await pumpEncounter(tester);
      expect(find.text('First turn'), findsOneWidget);

      await tester.tap(find.byKey(const Key('encounter-next')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Round 1'), findsOneWidget);
      expect(find.text('Jefe goblin'), findsWidgets);

      await tester.tap(find.byKey(const Key('encounter-next')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('encounter-next')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Round 2'), findsOneWidget);
    });
  });
}

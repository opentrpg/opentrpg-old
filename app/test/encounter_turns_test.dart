import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'encounter_fixtures.dart';
import 'helpers/encounter_fakes.dart';

void main() {
  group('Combat flow', () {
    testWidgets('without combatants it invites to add them', (tester) async {
      await pumpEncounter(tester, encounter: FakeEncounterRepository());

      expect(find.text('Nobody in combat'), findsOneWidget);
      expect(find.byKey(const Key('encounter-add-creature')), findsOneWidget);
      expect(find.byKey(const Key('encounter-add-party')), findsNothing);
      expect(find.byKey(const Key('encounter-next')), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(const Key('encounter-panel')),
          matching: find.byKey(const Key('encounter-start')),
        ),
        findsOneWidget,
      );
    });

    testWidgets('Start combat brings the party', (tester) async {
      final repository = FakeEncounterRepository(
        party: [
          makeCharacterCombatant(id: 'mirela', name: 'Mirela'),
          makeCharacterCombatant(id: 'tor', characterId: 'ch2', name: 'Tor'),
        ],
      );
      await pumpEncounter(tester, encounter: repository);

      await tester.tap(find.byKey(const Key('encounter-start')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('combatant-row-mirela')), findsOneWidget);
      expect(find.byKey(const Key('combatant-row-tor')), findsOneWidget);
      expect(find.byKey(const Key('encounter-start')), findsNothing);
      expect(find.textContaining('2 initiatives missing'), findsOneWidget);
    });

    testWidgets('Roll initiative rolls for monsters and NPCs; the players write theirs', (
      tester,
    ) async {
      final repository = await pumpEncounter(
        tester,
        encounter: FakeEncounterRepository(
          combatants: [
            makeCreatureCombatant(id: 'g1'),
            makeCharacterCombatant(id: 'ana', characterId: 'ch3', name: 'Ana', ownerUserId: null),
            makeCharacterCombatant(id: 'mirela', name: 'Mirela'),
            makeCharacterCombatant(id: 'tor', characterId: 'ch2', name: 'Tor'),
          ],
        ),
      );
      await tester.tap(find.byKey(const Key('encounter-roll')));
      await tester.pumpAndSettle();
      final byId = {for (final c in repository.combatants) c.id: c};
      expect(byId['g1']!.initiative, isNotNull);
      expect(byId['ana']!.initiative, isNotNull);
      expect(byId['mirela']!.initiative, isNull);
      expect(byId['tor']!.initiative, isNull);

      await tester.tap(find.byKey(const Key('encounter-roll')));
      await tester.pumpAndSettle();
      expect(find.textContaining('The initiatives of 2 players are missing'), findsOneWidget);
    });

    testWidgets('T passes the turn, Shift+T goes back, Shift+I rolls and Esc closes the sheet', (
      tester,
    ) async {
      final repository = await pumpEncounter(
        tester,
        encounter: FakeEncounterRepository(
          combatants: [
            makeCreatureCombatant(id: 'jefe', name: 'Jefe goblin', initiative: 17),
            makeCreatureCombatant(id: 'lobo', name: 'Lobo', index: 'wolf'),
          ],
        ),
      );

      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyI);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();
      expect(repository.combatants.every((c) => c.initiative != null), isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.keyT);
      await tester.pumpAndSettle();
      final first = repository.activeId;
      expect(first, isNotNull);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyT);
      await tester.pumpAndSettle();
      expect(repository.activeId, isNot(first));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyT);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();
      expect(repository.activeId, first);

      await tester.tap(find.byKey(const Key('combatant-row-jefe')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('encounter-dock')), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('encounter-dock')), findsNothing);
    });

    testWidgets('keys do nothing while typing in the hit point change', (tester) async {
      final repository = await pumpEncounter(tester);
      await tester.tap(find.byKey(const Key('combatant-row-jefe')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('hp-change-field')));
      await tester.sendKeyEvent(LogicalKeyboardKey.keyT);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(repository.activeId, isNull);
      expect(find.byKey(const Key('encounter-dock')), findsOneWidget);
    });

    testWidgets('Remove from combat asks for confirmation', (tester) async {
      await pumpEncounter(tester);
      await tester.tap(find.byKey(const Key('combatant-row-lobo')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('combatant-remove-lobo')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('combatant-row-lobo')), findsOneWidget);

      await tester.tap(find.byKey(const Key('combatant-remove-lobo')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('combatant-row-lobo')), findsNothing);
    });

    testWidgets('End combat removes the monsters and leaves the party without initiative', (
      tester,
    ) async {
      final repository = FakeEncounterRepository(
        activeId: 'jefe',
        round: 4,
        combatants: [
          makeCreatureCombatant(id: 'jefe', name: 'Jefe goblin', initiative: 17),
          makeCharacterCombatant(id: 'mirela', name: 'Mirela', initiative: 15),
        ],
      );
      await pumpEncounter(tester, encounter: repository);

      await tester.tap(find.byKey(const Key('encounter-end')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('End').last);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('combatant-row-jefe')), findsNothing);
      expect(find.byKey(const Key('combatant-row-mirela')), findsOneWidget);
      expect(repository.combatants.single.initiative, isNull);
      expect(find.textContaining('Round 1'), findsOneWidget);
      expect(find.text('First turn'), findsOneWidget);
    });
  });
}

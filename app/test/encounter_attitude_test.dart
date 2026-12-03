import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/encounter/encounter_models.dart';

import 'encounter_fixtures.dart';
import 'helpers/encounter_fakes.dart';

FakeEncounterRepository _mixed() => FakeEncounterRepository(
  combatants: [
    makeCreatureCombatant(id: 'jefe', name: 'Jefe goblin', initiative: 17),
    makeCharacterCombatant(id: 'mirela', name: 'Mirela', initiative: 15),
    makeCharacterCombatant(
      id: 'bo',
      characterId: 'ch2',
      name: 'Barquero',
      ownerUserId: null,
      initiative: 6,
      attitude: Attitude.neutral,
    ),
    makeCreatureCombatant(id: 'lobo', name: 'Lobo', index: 'wolf', initiative: 12),
  ],
);

void main() {
  group('Attitude', () {
    testWidgets('changes from the sheet and the row takes the colour and the word', (tester) async {
      final repository = await pumpEncounter(tester, encounter: _mixed());
      await tester.tap(find.byKey(const Key('combatant-row-lobo')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('attitude-ally-lobo')));
      await tester.pumpAndSettle();

      expect(repository.combatants.firstWhere((c) => c.id == 'lobo').attitude, Attitude.ally);
      expect(
        find.descendant(
          of: find.byKey(const Key('combatant-row-lobo')),
          matching: find.textContaining('Ally'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('the characters of players are always allies; the NPC can change', (tester) async {
      await pumpEncounter(tester, encounter: _mixed());
      await tester.tap(find.byKey(const Key('combatant-row-mirela')));
      await tester.pumpAndSettle();
      final enemy = tester.widget<OutlinedButton>(
        find.descendant(
          of: find.byKey(const Key('attitude-enemy-mirela')),
          matching: find.byType(OutlinedButton),
        ),
      );
      expect(enemy.onPressed, isNull);

      await tester.tap(find.byKey(const Key('combatant-row-bo')));
      await tester.pumpAndSettle();
      final npcEnemy = tester.widget<OutlinedButton>(
        find.descendant(
          of: find.byKey(const Key('attitude-enemy-bo')),
          matching: find.byType(OutlinedButton),
        ),
      );
      expect(npcEnemy.onPressed, isNotNull);
    });

    testWidgets('the filter counts each attitude and shows only one', (tester) async {
      await pumpEncounter(tester, encounter: _mixed());

      expect(filterCount('all'), '4');
      expect(filterCount('enemy'), '2');
      expect(filterCount('ally'), '1');
      expect(filterCount('neutral'), '1');

      await tester.tap(find.byKey(const Key('attitude-filter-enemy')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('combatant-row-jefe')), findsOneWidget);
      expect(find.byKey(const Key('combatant-row-lobo')), findsOneWidget);
      expect(find.byKey(const Key('combatant-row-mirela')), findsNothing);

      await tester.tap(find.byKey(const Key('attitude-filter-all')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('combatant-row-mirela')), findsOneWidget);
    });
  });
}

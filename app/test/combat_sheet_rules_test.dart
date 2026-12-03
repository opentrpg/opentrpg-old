import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';

import 'helpers/character_fakes.dart';

import 'combat_fixtures.dart';

void main() {
  group('sheet rules of the content packs', () {
    FakeCharactersRepository repo({
      List<Map<String, dynamic>>? attacks,
      Map<String, dynamic> sheetExtra = const {},
      int hp = 20,
    }) => FakeCharactersRepository(
      characters: [
        makeCharacterJson(
          status: 'Active',
          ownerUserId: 'u1',
          hitPointsCurrent: hp,
          temporaryHitPoints: 0,
          combat: makeCombatJson(attacks: attacks),
          sheetExtra: sheetExtra,
        ),
      ],
    );

    final hookSword = {
      'itemId': 'it9',
      'name': 'Espada garfio',
      'attackBonus': 5,
      'damage': '1d8+3',
      'damageType': 'Slashing',
      'properties': <String>[],
      'criticalRange': 19,
      'criticalRangeSource': 'Ojo atento (nivel 3)',
      'warnings': ['Requiere Fuerza 18; tienes 16.'],
    };
    final claws = {
      'name': 'Garras',
      'attackBonus': 5,
      'damage': '1d4+3',
      'damageType': 'Slashing',
      'properties': <String>[],
      'notes': 'Escamado',
      'natural': true,
    };

    testWidgets('an attack shows its critical range, notices and whether it is natural', (
      tester,
    ) async {
      await pumpCombat(tester, characters: repo(attacks: [hookSword, claws]));
      expect(find.text('Critical on 19-20 · Ojo atento (nivel 3)'), findsOneWidget);
      expect(find.byKey(const Key('attack-warning-0-0')), findsOneWidget);
      expect(find.text('Requiere Fuerza 18; tienes 16.'), findsOneWidget);
      expect(find.byKey(const Key('attack-crit-range-1')), findsNothing);
      expect(
        tester.widget<Text>(find.byKey(const Key('attack-notes-1'))).data,
        'Natural weapon · Escamado',
      );
    });

    testWidgets('with range 19 a natural 19 is a critical hit; with 20 it is not', (tester) async {
      await pumpCombat(tester, characters: repo(attacks: [hookSword, claws]), face: 19);
      await tapCombat(tester, 'attack-roll-0');
      expect(find.byKey(const Key('dice-critical')), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(tester.widget<FilterChip>(find.byKey(const Key('attack-crit-0'))).selected, isTrue);

      await tapCombat(tester, 'attack-roll-1');
      expect(find.byKey(const Key('dice-critical')), findsNothing);
    });

    testWidgets('death saving throws draw as many failures as the sheet asks for', (tester) async {
      final down = repo(
        hp: 0,
        sheetExtra: {'deathSaveFailuresToDie': 4, 'deathSaveFailuresSource': 'Tenaz (nivel 2)'},
      );
      await pumpCombat(tester, characters: down);
      expect(find.byKey(const Key('death-failure-3')), findsOneWidget);
      expect(find.byKey(const Key('death-failure-4')), findsNothing);
      expect(find.byKey(const Key('death-success-3')), findsNothing);
      expect(find.text('You die with 4 failures (Tenaz (nivel 2)).'), findsOneWidget);
      await tapCombat(tester, 'death-failure-2');
      expect(down.combatPatches.last.deathSaveFailures, 3);
      expect(find.byKey(const Key('death-save-banner')), findsOneWidget);
    });

    testWidgets('without its own rule they are still three failures', (tester) async {
      await pumpCombat(tester, characters: repo(hp: 0));
      expect(find.byKey(const Key('death-failure-2')), findsOneWidget);
      expect(find.byKey(const Key('death-failure-3')), findsNothing);
      expect(find.byKey(const Key('death-failures-to-die')), findsNothing);
    });
  });
}

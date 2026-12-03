import 'package:flutter/material.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';

import 'helpers/character_fakes.dart';

import 'combat_fixtures.dart';

void main() {
  group('concentration', () {
    FakeCharactersRepository concentrating({
      int? dc,
      bool ended = false,
      List<Map<String, dynamic>>? classes,
      Map<String, dynamic>? combat,
    }) =>
        FakeCharactersRepository(
            characters: [
              makeCharacterJson(
                status: 'Active',
                temporaryHitPoints: 0,
                combat: combat ?? makeCombatJson(),
                classes: classes,
                concentratingOnSpellIndex: 'bless',
              ),
            ],
          )
          ..nextConcentrationDc = dc
          ..nextConcentrationEnded = ended;

    testWidgets(
      'damage to a concentrating character asks for the saving throw with the server DC',
      (tester) async {
        final repo = concentrating(dc: 12);
        await pumpCombat(tester, characters: repo);
        await tester.enterText(find.byKey(const Key('hp-amount')), '24');
        await tapCombat(tester, 'hp-minus');

        expect(find.byKey(const Key('concentration-save-dialog')), findsOneWidget);
        expect(
          find.textContaining('¿Superaste la salvación de Constitución (CD 12)?'),
          findsOneWidget,
        );
        await tapCombat(tester, 'concentration-save-yes');
        expect(repo.concentrationCalls, isEmpty);
        expect(statesCombat(tester), 'Concentración: Bless');
      },
    );

    testWidgets('"No" ends the concentration', (tester) async {
      final repo = concentrating(dc: 10);
      await pumpCombat(tester, characters: repo);
      await tapCombat(tester, 'hp-minus');
      await tapCombat(tester, 'concentration-save-no');

      expect(repo.concentrationCalls, [null]);
      expect(statesCombat(tester), 'Sin estados');
      expect(find.text('−1 PG a Thorin · Pierdes la concentración en Bless.'), findsOneWidget);
    });

    testWidgets('if the concentration ends by itself (0 HP) it only warns', (tester) async {
      final repo = concentrating(ended: true);
      await pumpCombat(tester, characters: repo);
      await tapCombat(tester, 'hp-minus');

      expect(find.byKey(const Key('concentration-save-dialog')), findsNothing);
      expect(find.text('−1 PG a Thorin · Pierdes la concentración en Bless.'), findsOneWidget);
      expect(repo.concentrationCalls, isEmpty);
    });

    testWidgets('without concentration nothing is asked', (tester) async {
      final repo = repoCombat(temp: 0);
      repo.nextConcentrationDc = 10;
      await pumpCombat(tester, characters: repo);
      await tapCombat(tester, 'hp-minus');
      expect(find.byKey(const Key('concentration-save-dialog')), findsNothing);
      expect(repo.damageCalls, [1]);
    });

    testWidgets(
      "casting Hunter's Mark while concentrating on another spell asks for confirmation",
      (tester) async {
        final repo = concentrating(
          classes: [
            {'classIndex': 'ranger', 'className': 'Ranger', 'level': 6},
          ],
          combat: makeCombatJson(
            classPanels: [
              {'classIndex': 'ranger', 'level': 6, 'data': <String, dynamic>{}},
            ],
          ),
        );
        await pumpCombat(tester, characters: repo);

        await tapCombat(tester, 'ranger-hunters-mark');
        expect(find.text('Dejarás de concentrarte en Bless.'), findsOneWidget);
        await tapCombat(tester, 'concentration-replace-cancel');
        expect(repo.concentrationCalls, isEmpty);

        await tapCombat(tester, 'ranger-hunters-mark');
        await tapCombat(tester, 'concentration-replace-confirm');
        expect(repo.concentrationCalls, ['hunters-mark']);
      },
    );
  });
}

import 'package:material_ui/material_ui.dart' hide Page;

import 'helpers/combat_tabs.dart';

import 'package:flutter_test/flutter_test.dart';

import 'helpers/character_fakes.dart';

import 'class_panel_renderer_fixtures.dart' show rangerJson;
import 'class_panels_six_fixtures.dart';
import 'combat_fixtures.dart';
import 'combat_server_panels_fixtures.dart';

void main() {
  group('concentration', () {
    FakeCharactersRepository concentrating({int? dc, bool ended = false}) =>
        FakeCharactersRepository(
            characters: [
              makeCharacterJson(
                status: 'Active',
                temporaryHitPoints: 0,
                combat: makeCombatJson(),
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
        await openHpSheet(tester);
        await tester.enterText(find.byKey(const Key('hp-amount')), '24');
        await tapCombat(tester, 'hp-minus');

        expect(find.byKey(const Key('concentration-save-dialog')), findsOneWidget);
        expect(find.textContaining('Did you pass the Constitution save (DC 12)?'), findsOneWidget);
        await tapCombat(tester, 'concentration-save-yes');
        expect(repo.concentrationCalls, isEmpty);
        expect(statesCombat(tester), 'Concentración: Bless');
      },
    );

    testWidgets('"No" ends the concentration', (tester) async {
      final repo = concentrating(dc: 10);
      await pumpCombat(tester, characters: repo);
      await openHpSheet(tester);
      await tapCombat(tester, 'hp-minus');
      await tapCombat(tester, 'concentration-save-no');

      expect(repo.concentrationCalls, [null]);
      expect(statesCombat(tester), 'No states');
      expect(find.text('−1 HP to Thorin · You lose concentration on Bless.'), findsOneWidget);
    });

    testWidgets('if the concentration ends by itself (0 HP) it only warns', (tester) async {
      final repo = concentrating(ended: true);
      await pumpCombat(tester, characters: repo);
      await openHpSheet(tester);
      await tapCombat(tester, 'hp-minus');

      expect(find.byKey(const Key('concentration-save-dialog')), findsNothing);
      expect(find.text('−1 HP to Thorin · You lose concentration on Bless.'), findsOneWidget);
      expect(repo.concentrationCalls, isEmpty);
    });

    testWidgets('without concentration nothing is asked', (tester) async {
      final repo = repoCombat(temp: 0);
      repo.nextConcentrationDc = 10;
      await pumpCombat(tester, characters: repo);
      await openHpSheet(tester);
      await tapCombat(tester, 'hp-minus');
      expect(find.byKey(const Key('concentration-save-dialog')), findsNothing);
      expect(repo.damageCalls, [1]);
    });

    testWidgets(
      "casting Hunter's Mark while concentrating on another spell asks for confirmation",
      (tester) async {
        final repo = RunPanelsRepository(
          characters: [
            makeCharacterJson(
              status: 'Active',
              ownerUserId: 'u1',
              temporaryHitPoints: 0,
              classes: rangerClasses,
              combat: combatWithPanels([rangerJson()]),
              concentratingOnSpellIndex: 'bless',
            ),
          ],
        );
        await pumpCombat(tester, characters: repo);

        await tapCombat(tester, 'hunters-mark-use');
        expect(find.text('You will stop concentrating on Bless.'), findsOneWidget);
        await tapCombat(tester, 'concentration-replace-cancel');
        expect(repo.runs, isEmpty);

        await tapCombat(tester, 'hunters-mark-use');
        await tapCombat(tester, 'concentration-replace-confirm');
        expect(repo.runs.single.row, 'hunters-mark');
        expect(repo.runs.single.classIndex, 'ranger');
      },
    );
  });
}

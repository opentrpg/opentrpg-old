import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';

import 'helpers/character_fakes.dart';
import 'helpers/combat_tabs.dart';
import 'helpers/fakes.dart';

import 'combat_fixtures.dart';

void main() {
  group('hit points', () {
    testWidgets('HP - applies the damage with the damage endpoint and lowers the shown value', (
      tester,
    ) async {
      final repo = repoCombat(temp: 0);
      await pumpCombat(tester, characters: repo);
      expect(find.text('20 / 28'), findsOneWidget);

      await openHpSheet(tester);
      await tapCombat(tester, 'hp-minus');
      expect(repo.damageCalls, [1]);
      expect(repo.combatPatches, isEmpty);
      expect(find.text('19 / 28'), findsOneWidget);
      expect(find.text('20 / 28'), findsNothing);
    });

    testWidgets('damage consumes temporary HP first; healing does not exceed the maximum', (
      tester,
    ) async {
      final repo = repoCombat(temp: 3);
      await pumpCombat(tester, characters: repo);
      await openHpSheet(tester);
      await tester.enterText(find.byKey(const Key('hp-amount')), '5');
      await tapCombat(tester, 'hp-minus');
      expect(repo.damageCalls, [5]);
      expect(find.text('18 / 28'), findsOneWidget);
      expect(find.text('+ temp'), findsOneWidget);

      await openHpSheet(tester);
      await tester.enterText(find.byKey(const Key('hp-amount')), '50');
      await tapCombat(tester, 'hp-plus');
      expect(repo.combatPatches.last.hitPointsCurrent, 28);
      expect(find.text('28 / 28'), findsOneWidget);
    });

    testWidgets('a network failure shows "No connection" and changes nothing', (tester) async {
      final repo = repoCombat(temp: 0);
      await pumpCombat(tester, characters: repo);
      repo.error = dioError(null);
      await openHpSheet(tester);
      await tapCombat(tester, 'hp-minus');
      expect(find.textContaining('No connection'), findsOneWidget);
      expect(find.text('20 / 28'), findsOneWidget);
    });

    testWidgets('temporary HP, inspiration and concentration', (tester) async {
      final json = makeCharacterJson(status: 'Active', combat: makeCombatJson())
        ..['concentratingOnSpellIndex'] = 'bless';
      final withConcentration = FakeCharactersRepository(characters: [json]);
      await pumpCombat(tester, characters: withConcentration);

      tester.view.physicalSize = const Size(700, 7000);
      await tester.pumpAndSettle();
      expect(find.text('+3 temp'), findsOneWidget);
      expect(find.text('Temporary HP: 3'), findsNothing);
      final hpCenter = tester.getCenter(find.byKey(const Key('combat-hp'))).dy;
      final chipCenter = tester.getCenter(find.byKey(const Key('temp-hp'))).dy;
      expect((hpCenter - chipCenter).abs(), lessThan(4));

      await tapCombat(tester, 'temp-hp');
      await tester.enterText(find.byKey(const Key('number-field')), '7');
      await tapCombat(tester, 'number-confirm');
      expect(withConcentration.combatPatches.last.temporaryHitPoints, 7);

      expect(statesCombat(tester), 'Concentración: Bless');
      expect(find.byKey(const Key('concentration-chip')), findsNothing);
      expect(find.byKey(const Key('inspiration')), findsNothing);
      await openCombatSection(tester, 'status');
      expect(chipCombat('concentration-chip'), findsOneWidget);
      await tapCombat(tester, 'concentration-lose');
      expect(withConcentration.concentrationCalls, [null]);
      expect(find.byKey(const Key('concentration-chip')), findsNothing);
      expect(statesCombat(tester), 'No states');

      await tapCombat(tester, 'inspiration-spend');
      expect(withConcentration.combatPatches.last.inspirationPoints, 0);
    });
  });
}

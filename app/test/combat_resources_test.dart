import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';

import 'helpers/character_fakes.dart';
import 'helpers/combat_tabs.dart';

import 'combat_fixtures.dart';

void main() {
  group('resources and consumables', () {
    testWidgets('pips for few uses and a pool bar for many', (tester) async {
      final repo = repoCombat(
        combat: makeCombatJson(
          resources: [
            {'id': 'r1', 'name': 'Second Wind', 'max': 1, 'used': 0, 'recharge': 'ShortRest'},
            {'id': 'r2', 'name': 'Lay on Hands', 'max': 25, 'used': 5, 'recharge': 'LongRest'},
          ],
          onceSinceLongRest: [
            {'key': 'relentless', 'name': 'Relentless Endurance', 'used': false},
          ],
        ),
      );
      await pumpCombat(tester, characters: repo);
      await openCombatSection(tester, 'resources');
      expect(find.byKey(const Key('resource-r1-pips')), findsOneWidget);
      expect(find.byKey(const Key('resource-r2-pool')), findsOneWidget);
      expect(find.text('20 / 25'), findsOneWidget);
      expect(find.byKey(const Key('once-relentless')), findsOneWidget);

      await tapCombat(tester, 'resource-r1-pips');
      expect(repo.resourceSpends, [(id: 'r1', amount: 1)]);
      await tapCombat(tester, 'resource-r2-minus');
      expect(repo.resourceSpends.last, (id: 'r2', amount: 1));
      expect(find.text('19 / 25'), findsOneWidget);
      await tapCombat(tester, 'resource-r2-plus');
      expect(repo.resourceRestores.last, (id: 'r2', amount: 1));

      await tapCombat(tester, 'resource-r2-pool');
      await tester.enterText(find.byKey(const Key('number-field')), '10');
      await tapCombat(tester, 'number-confirm');
      expect(repo.resourceSpends.last, (id: 'r2', amount: 10));
    });

    testWidgets('recovering on rolling initiative and rolling the recharge of a resource', (
      tester,
    ) async {
      final repo = repoCombat(
        combat: makeCombatJson(
          resources: [
            {
              'id': 'r1',
              'name': 'Chispa de ejemplo',
              'max': 2,
              'used': 2,
              'recharge': 'Initiative',
            },
            {
              'id': 'r2',
              'name': 'Aliento de ejemplo',
              'max': 1,
              'used': 1,
              'recharge': 'Never',
              'rechargeRoll': {'dice': 'd6', 'min': 5},
            },
          ],
        ),
      );
      await pumpCombat(tester, characters: repo);
      await openCombatSection(tester, 'resources');
      expect(find.text('Recover on rolling initiative'), findsOneWidget);
      expect(find.text('Roll recharge (d6 ≥ 5)'), findsOneWidget);

      await tapCombat(tester, 'resources-initiative');
      expect(repo.initiativeRecharges, 1);

      await tapCombat(tester, 'resource-r2-recharge-roll');
      await tester.enterText(find.byKey(const Key('number-field')), '3');
      await tapCombat(tester, 'number-confirm');
      expect(repo.rechargeRolls, [(id: 'r2', value: 3)]);
      expect(find.text('Aliento de ejemplo does not recharge this time.'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      await tapCombat(tester, 'resource-r2-recharge-roll');
      await tester.enterText(find.byKey(const Key('number-field')), '6');
      await tapCombat(tester, 'number-confirm');
      expect(repo.rechargeRolls.last, (id: 'r2', value: 6));
      expect(find.text('Aliento de ejemplo recharges.'), findsOneWidget);
    });

    testWidgets('without initiative resources the button does not appear', (tester) async {
      final repo = repoCombat(
        combat: makeCombatJson(
          resources: [
            {'id': 'r1', 'name': 'Second Wind', 'max': 1, 'used': 0, 'recharge': 'ShortRest'},
            {'id': 'r2', 'name': 'Escena de ejemplo', 'max': 1, 'used': 0, 'recharge': 'Scene'},
            {
              'id': 'r3',
              'name': 'Marea de ejemplo',
              'max': 1,
              'used': 0,
              'recharge': 'Custom',
              'rechargeText': 'Al subir la marea',
            },
          ],
        ),
      );
      await pumpCombat(tester, characters: repo);
      await openCombatSection(tester, 'resources');
      expect(find.byKey(const Key('resources-initiative')), findsNothing);
      expect(find.byKey(const Key('resource-r1-recharge-roll')), findsNothing);
      expect(find.text('Each scene'), findsOneWidget);
      expect(find.text('Al subir la marea'), findsOneWidget);
    });

    testWidgets('options with a cost appear next to their resource with "Usar"', (tester) async {
      final repo = repoCombat(
        combat: makeCombatJson(
          resources: [
            {
              'id': 'r1',
              'key': 'ki',
              'name': 'Ki',
              'max': 4,
              'used': 1,
              'recharge': 'ShortRest',
              'isAuto': true,
              'options': [
                {
                  'index': 'golpe-sereno',
                  'name': 'Golpe sereno',
                  'resource': 'ki',
                  'resourceName': 'Ki',
                  'amount': 2,
                },
                {
                  'index': 'rafaga-ejemplo',
                  'name': 'Ráfaga de ejemplo',
                  'resource': 'ki',
                  'resourceName': 'Ki',
                  'amount': 4,
                },
              ],
            },
          ],
        ),
      );
      await pumpCombat(tester, characters: repo);
      await openCombatSection(tester, 'resources');
      expect(find.byKey(const Key('resource-r1-option-golpe-sereno')), findsOneWidget);
      expect(find.text('Golpe sereno'), findsOneWidget);
      expect(find.text('2 Ki'), findsOneWidget);

      final tooDear = tester.widget<ButtonStyleButton>(
        find.byKey(const Key('resource-r1-use-rafaga-ejemplo')),
      );
      expect(tooDear.onPressed, isNull);

      await tapCombat(tester, 'resource-r1-use-golpe-sereno');
      expect(repo.resourceSpends, [(id: 'r1', amount: 2)]);
      final now = tester.widget<ButtonStyleButton>(
        find.byKey(const Key('resource-r1-use-golpe-sereno')),
      );
      expect(now.onPressed, isNull);
    });
  });
}

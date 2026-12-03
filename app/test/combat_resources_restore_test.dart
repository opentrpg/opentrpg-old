import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

import 'helpers/character_fakes.dart';
import 'helpers/combat_tabs.dart';
import 'helpers/item_fakes.dart';

import 'combat_fixtures.dart';

void main() {
  group('resources and consumables', () {
    testWidgets('the player does not restore automatic resources by hand; the DM does', (
      tester,
    ) async {
      final resources = [
        {
          'id': 'r1',
          'key': 'ki',
          'name': 'Ki',
          'max': 4,
          'used': 2,
          'recharge': 'ShortRest',
          'isAuto': true,
        },
        {
          'id': 'r2',
          'key': 'lay-on-hands',
          'name': 'Lay on Hands',
          'max': 25,
          'used': 5,
          'recharge': 'LongRest',
          'isAuto': true,
        },
        {
          'id': 'r3',
          'key': 'sorcery-points',
          'name': 'Sorcery Points',
          'max': 4,
          'used': 2,
          'recharge': 'LongRest',
          'isAuto': true,
          'playerRestore': true,
        },
        {'id': 'r4', 'name': 'Varita', 'max': 7, 'used': 3, 'recharge': 'Dawn'},
      ];
      final repo = repoCombat(combat: makeCombatJson(resources: resources));
      await pumpCombat(tester, characters: repo);
      await openCombatSection(tester, 'resources');

      await tester.longPress(find.byKey(const Key('resource-r1-pips')));
      await tester.pumpAndSettle();
      final plus = tester.widget<IconButton>(find.byKey(const Key('resource-r2-plus')));
      expect(plus.onPressed, isNull);
      expect(repo.resourceRestores, isEmpty);
      await tester.longPress(find.byKey(const Key('resource-r3-pips')));
      await tester.pumpAndSettle();
      await tester.longPress(find.byKey(const Key('resource-r4-pips')));
      await tester.pumpAndSettle();
      expect(repo.resourceRestores, [(id: 'r3', amount: 1), (id: 'r4', amount: 1)]);
    });

    testWidgets('the DM restores automatic resources', (tester) async {
      final repo = repoCombat(
        combat: makeCombatJson(
          resources: [
            {
              'id': 'r1',
              'key': 'ki',
              'name': 'Ki',
              'max': 4,
              'used': 2,
              'recharge': 'ShortRest',
              'isAuto': true,
            },
          ],
        ),
      );
      await pumpCombat(tester, characters: repo, role: CampaignRole.dm);
      await openCombatSection(tester, 'resources');
      await tester.longPress(find.byKey(const Key('resource-r1-pips')));
      await tester.pumpAndSettle();
      expect(repo.resourceRestores, [(id: 'r1', amount: 1)]);
    });

    testWidgets('a resource with a die offers "Tirar", which spends a use and rolls', (
      tester,
    ) async {
      final repo = repoCombat(
        combat: makeCombatJson(
          resources: [
            {
              'id': 'r1',
              'key': 'tacticos-ejemplo-dados',
              'name': 'Dados de táctica',
              'max': 4,
              'used': 1,
              'recharge': 'ShortRest',
              'isAuto': true,
              'dice': '1d8',
              'source': 'Ventaja táctica (nivel 3)',
              'breakdown': {
                'total': 4,
                'parts': [
                  {
                    'source': 'feature',
                    'label': 'Ventaja táctica (nivel 3), tabla desde el nivel 3',
                    'value': 4,
                  },
                ],
              },
            },
            {
              'id': 'r2',
              'name': 'Agotado',
              'max': 2,
              'used': 2,
              'recharge': 'LongRest',
              'dice': '1d6',
            },
            {'id': 'r3', 'name': 'Sin dado', 'max': 2, 'used': 0, 'recharge': 'LongRest'},
          ],
        ),
      );
      await pumpCombat(tester, characters: repo, face: 5);
      await openCombatSection(tester, 'resources');

      expect(find.text('Roll 1d8'), findsOneWidget);
      expect(find.byKey(const Key('resource-r3-roll')), findsNothing);
      final exhausted = tester.widget<ButtonStyleButton>(find.byKey(const Key('resource-r2-roll')));
      expect(exhausted.onPressed, isNull);
      expect(find.text(' · Ventaja táctica (nivel 3)'), findsOneWidget);

      await tapCombat(tester, 'resource-r1-roll');
      expect(repo.resourceSpends, [(id: 'r1', amount: 1)]);
      expect(find.byKey(const Key('dice-result')), findsOneWidget);
      expect(find.text('Dados de táctica'), findsWidgets);
      expect(tester.widget<Text>(find.byKey(const Key('dice-result-total'))).data, '5');
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      await tapCombat(tester, 'stat-resource-r1-max');
      expect(find.text('Ventaja táctica (nivel 3), tabla desde el nivel 3'), findsOneWidget);
    });

    testWidgets('"Usar" spends the consumable of the inventory', (tester) async {
      final inventory = FakeInventoryRepository(
        items: {
          'ch1': [makeCharacterItem(id: 'p1', quantity: 2)],
        },
      );
      await pumpCombat(
        tester,
        characters: repoCombat(
          combat: makeCombatJson(
            quickConsumables: [
              {'itemId': 'p1', 'name': 'Potion of Healing', 'quantity': 2},
            ],
          ),
        ),
        inventory: inventory,
      );
      await openCombatSection(tester, 'more');
      expect(find.text('Potion of Healing'), findsOneWidget);
      expect(find.text('Quantity: 2'), findsOneWidget);
      await tapCombat(tester, 'consumable-use-p1');
      expect(inventory.used, ['p1']);
      expect(find.text('Used: Potion of Healing.'), findsOneWidget);
    });
  });
}

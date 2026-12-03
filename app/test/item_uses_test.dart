import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/requirements/requirement.dart';
import 'package:opentrpg_core/features/items/data/models.dart';

import 'helpers/character_fakes.dart';
import 'helpers/combat_tabs.dart';
import 'helpers/item_fakes.dart';
import 'combat_fixtures.dart';
import 'items_fixtures.dart';

void main() {
  group('item uses', () {
    test('an inventory entry parses its uses', () {
      final item = CharacterItem.fromJson({
        'id': 'w1',
        'charges': 2,
        'chargesMax': 3,
        'effective': {'name': 'Varita', 'category': 'MagicItem'},
        'uses': {'current': 2, 'max': 3, 'recharge': 'Custom', 'rechargeText': 'Al amanecer'},
      });
      expect((item.uses!.current, item.uses!.max, item.uses!.rechargeText), (2, 3, 'Al amanecer'));
      expect(CharacterItem.fromJson({'id': 'x', 'effective': const {}}).uses, isNull);
    });

    testWidgets('the inventory tile shows the uses with their recharge', (tester) async {
      final inventory = FakeInventoryRepository(
        items: {
          'ch1': [
            makeCharacterItem(
              id: 'wand',
              templateId: 't-wand',
              charges: 2,
              effective: makeEffective(name: 'Varita', category: 'MagicItem', damageDice: null),
              uses: const ElementUses(current: 2, max: 3, recharge: 'ShortRest'),
            ),
          ],
        },
      );
      await pumpAppItems(tester, location: '/characters/ch1', inventory: inventory);
      await openInventoryItems(tester);

      expect(find.byKey(const Key('inv-uses-wand')), findsOneWidget);
      expect(find.text('Uses: 2 of 3 · Short rest'), findsOneWidget);
      expect(find.text('Charges 2/2'), findsNothing);
    });

    testWidgets('the combat consumables show item uses and spend them through the inventory', (
      tester,
    ) async {
      final inventory = FakeInventoryRepository(
        items: {
          'ch1': [makeCharacterItem(id: 'w1', charges: 1)],
        },
      );
      await pumpCombat(
        tester,
        characters: repoCombat(
          combat: makeCombatJson(
            quickConsumables: [
              {
                'itemId': 'w1',
                'name': 'Varita',
                'quantity': 1,
                'charges': 1,
                'uses': {'current': 1, 'max': 3, 'recharge': 'Day'},
              },
            ],
          ),
        ),
        inventory: inventory,
      );
      await openCombatSection(tester, 'more');
      expect(find.text('Uses: 1 of 3 · Each day'), findsOneWidget);
      await tapCombat(tester, 'consumable-use-w1');
      expect(inventory.used, ['w1']);
    });
  });
}

import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/items/dnd5e_item.dart';

import 'helpers/item_fakes.dart';
import 'items_fixtures.dart';

void main() {
  group('inventory', () {
    testWidgets('shows money, weight, attunement and the groups', (tester) async {
      final inventory = FakeInventoryRepository(
        money: {'ch1': 1550},
        items: {
          'ch1': [
            makeCharacterItem(id: 'a', equipped: true, attuned: true),
            makeCharacterItem(
              id: 'b',
              templateId: 't-rope',
              quantity: 3,
              effective: makeEffective(name: 'Rope', category: 'AdventuringGear', damageDice: null),
            ),
            makeCharacterItem(
              id: 'c',
              templateId: 't-potion',
              quantity: 2,
              effective: makeEffective(name: 'Potion', category: 'Consumable', damageDice: null),
            ),
          ],
        },
      );
      await pumpAppItems(tester, location: '/characters/ch1', inventory: inventory);
      await openInventoryItems(tester);

      expect(find.text('15.5 gp'), findsOneWidget);
      expect(find.text('Weight 12.5 / 240 lb'), findsOneWidget);
      expect(find.text('Attuned 1/3'), findsOneWidget);
      expect(find.text('EQUIPPED (1)'), findsOneWidget);
      expect(find.text('BACKPACK (1)'), findsOneWidget);
      expect(find.text('CONSUMABLES (1)'), findsOneWidget);
      expect(find.text('×3'), findsOneWidget);
      expect(find.text('Attuned'), findsOneWidget);

      await tester.tap(find.byKey(const Key('inventory-money')));
      await tester.pumpAndSettle();
      expect(find.text('Coins'), findsOneWidget);
      expect(find.text('1 pp'), findsOneWidget);
      expect(find.text('5 gp'), findsOneWidget);
      expect(find.text('5 sp'), findsOneWidget);
    });
    testWidgets('an item with an override shows the marker and the detail marks the field', (
      tester,
    ) async {
      final inventory = FakeInventoryRepository(
        items: {
          'ch1': [
            makeCharacterItem(
              id: 'mod',
              overrides: dnd5eItemOverrides(damageDice: '1d10'),
              effective: makeEffective(name: 'Longsword +1', damageDice: '1d10'),
            ),
            makeCharacterItem(id: 'plain', templateId: 't-dagger'),
          ],
        },
      );
      await pumpAppItems(tester, location: '/characters/ch1', inventory: inventory);
      await openInventoryItems(tester);

      expect(find.byKey(const Key('inv-mark-mod')), findsOneWidget);
      expect(find.byKey(const Key('inv-mark-plain')), findsNothing);

      await menuItems(tester, 'mod', 'View details');
      expect(find.byKey(const Key('effective-title')), findsOneWidget);
      expect(find.byKey(const Key('override-mark-damage')), findsOneWidget);
      expect(find.byKey(const Key('override-mark-rarity')), findsNothing);
      expect(find.textContaining('1d10 slashing'), findsOneWidget);
    });
    testWidgets('an item without a template is marked as custom', (tester) async {
      final inventory = FakeInventoryRepository(
        items: {
          'ch1': [makeCharacterItem(id: 'custom', templateId: null)],
        },
      );
      await pumpAppItems(tester, location: '/characters/ch1', inventory: inventory);
      await openInventoryItems(tester);
      expect(find.byKey(const Key('inv-mark-custom')), findsOneWidget);
    });
    testWidgets('equip, attune and use call the server', (tester) async {
      final inventory = FakeInventoryRepository(
        items: {
          'ch1': [
            makeCharacterItem(
              id: 'ring',
              templateId: 't-ring',
              effective: makeEffective(
                name: 'Ring',
                category: 'MagicItem',
                damageDice: null,
                requiresAttunement: true,
              ),
            ),
            makeCharacterItem(
              id: 'pot',
              templateId: 't-potion',
              quantity: 2,
              effective: makeEffective(name: 'Potion', category: 'Consumable', damageDice: null),
            ),
          ],
        },
      );
      await pumpAppItems(tester, location: '/characters/ch1', inventory: inventory);
      await openInventoryItems(tester);

      await menuItems(tester, 'ring', 'Equip');
      expect(inventory.patches.single.patch.equipped, isTrue);
      expect(find.text('Item equipped.'), findsOneWidget);
      expect(find.text('EQUIPPED (1)'), findsOneWidget);

      await menuItems(tester, 'ring', 'Attune');
      expect(inventory.patches.last.patch.system?['attuned'], isTrue);
      expect(find.text('Attuned 1/3'), findsOneWidget);

      await menuItems(tester, 'pot', 'Use');
      expect(inventory.used, ['pot']);
      expect(find.byKey(const Key('inv-qty-pot')), findsOneWidget);
      expect(find.text('×1'), findsWidgets);
    });
  });
}

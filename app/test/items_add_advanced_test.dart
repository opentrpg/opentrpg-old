import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_dnd5e/items/dnd5e_item.dart';

import 'helpers/item_fakes.dart';
import 'items_fixtures.dart';

void main() {
  group('add item', () {
    testWidgets('a modifier value out of range does not allow saving', (tester) async {
      final inventory = FakeInventoryRepository();
      await pumpAppItems(
        tester,
        location: '/characters/ch1',
        inventory: inventory,
        role: CampaignRole.dm,
      );
      await openInventoryItems(tester);
      await tapItems(tester, find.byKey(const Key('inventory-add')));
      await tapItems(tester, find.byKey(const Key('tab-add-advanced')));
      await tester.enterText(find.byKey(const Key('item-form-name')), 'Anillo roto');
      await tapItems(tester, find.byKey(const Key('modifier-add')));
      await tester.enterText(find.byKey(const Key('modifier-value-0')), '99');
      await tapVisibleItems(tester, find.byKey(const Key('composer-submit')));

      expect(find.text('Between -10 and 30'), findsOneWidget);
      expect(inventory.added, isEmpty);
    });
    testWidgets('the item detail lists the modifiers with their override marker', (tester) async {
      final inventory = FakeInventoryRepository(
        items: {
          'ch1': [
            makeCharacterItem(
              id: 'gloves',
              overrides: dnd5eItemOverrides(
                modifiers: const [ItemModifier(kind: 'AbilityBonus', target: 'dex', value: 3)],
              ),
              effective: makeEffective(
                name: 'Guantes ágiles',
                category: 'MagicItem',
                damageDice: null,
                modifiers: const [
                  ItemModifier(kind: 'AbilityBonus', target: 'dex', value: 3),
                  ItemModifier(kind: 'AbilitySet', target: 'str', value: 19),
                  ItemModifier(kind: 'SaveBonus', value: 1),
                  ItemModifier(kind: 'SkillBonus', target: 'stealth', value: 2),
                  ItemModifier(kind: 'ArmorClassBonus', value: 1),
                ],
              ),
            ),
          ],
        },
      );
      await pumpAppItems(tester, location: '/characters/ch1', inventory: inventory);
      await openInventoryItems(tester);
      await menuItems(tester, 'gloves', 'View details');

      expect(find.text('EFFECTS'), findsOneWidget);
      expect(find.text('• +3 Dexterity'), findsOneWidget);
      expect(find.text('• Strength 19'), findsOneWidget);
      expect(find.text('• +1 to all saves'), findsOneWidget);
      expect(find.text('• +2 Stealth'), findsOneWidget);
      expect(find.text('• +1 AC'), findsOneWidget);
      expect(find.byKey(const Key('override-mark-modifiers')), findsOneWidget);
    });
    testWidgets('advanced from scratch sends the name and the category', (tester) async {
      final inventory = FakeInventoryRepository();
      await pumpAppItems(
        tester,
        location: '/characters/ch1',
        inventory: inventory,
        role: CampaignRole.dm,
      );
      await openInventoryItems(tester);
      await tapItems(tester, find.byKey(const Key('inventory-add')));
      await tapItems(tester, find.byKey(const Key('tab-add-advanced')));

      await tapVisibleItems(tester, find.byKey(const Key('composer-submit')));
      expect(find.text('Enter a name'), findsOneWidget);
      expect(inventory.added, isEmpty);

      await tester.enterText(find.byKey(const Key('item-form-name')), 'Daga rara');
      await tapVisibleItems(tester, find.byKey(const Key('composer-submit')));

      final added = inventory.added.single;
      expect(added.templateId, isNull);
      expect(added.overrides.name, 'Daga rara');
      expect(added.overrides.category, 'AdventuringGear');
    });
  });
}

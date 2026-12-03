import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/items/data/campaign_items_repository.dart';
import 'package:opentrpg_core/features/items/data/models.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart' hide Page;

import 'helpers/item_fakes.dart';
import 'items_fixtures.dart';

void main() {
  group('add item', () {
    testWidgets('an Active player adds quickly and sees the approval message', (tester) async {
      final inventory = FakeInventoryRepository(requiresApproval: true);
      await pumpAppItems(tester, location: '/characters/ch1', inventory: inventory);
      await openInventoryItems(tester);

      await tapItems(tester, find.byKey(const Key('inventory-add')));
      expect(find.text('Add item'), findsWidgets);
      await tapItems(tester, find.byKey(const Key('item-t-sword')));
      await tester.enterText(find.byKey(const Key('quick-quantity')), '2');
      await tester.pump();
      await tapItems(tester, find.byKey(const Key('quick-add')));

      expect(inventory.added.single.templateId, 't-sword');
      expect(inventory.added.single.quantity, 2);
      expect(inventory.added.single.overrides.isEmpty, isTrue);
      expect(find.text('Sent to the DM for approval'), findsOneWidget);
      expect(find.byKey(const Key('inventory-add')), findsOneWidget);
    });
    testWidgets('the DM adds directly: the item appears in the inventory', (tester) async {
      final inventory = FakeInventoryRepository(
        templates: {'t-sword': makeEffective(name: 'Longsword')},
      );
      await pumpAppItems(
        tester,
        location: '/characters/ch1',
        inventory: inventory,
        role: CampaignRole.dm,
      );
      await openInventoryItems(tester);

      await tapItems(tester, find.byKey(const Key('inventory-add')));
      await tapItems(tester, find.byKey(const Key('item-t-sword')));
      await tapItems(tester, find.byKey(const Key('quick-add')));

      expect(find.text('Item added to the inventory.'), findsOneWidget);
      expect(find.text('Longsword'), findsOneWidget);
    });
    testWidgets('searching "longsword" finds the SRD Longsword (glossary)', (tester) async {
      final items = FakeCampaignItemsRepository(
        srd: [
          const ItemSummary(id: 't-ls', name: 'Longsword', index: 'longsword', category: 'Weapon'),
          const ItemSummary(id: 't-dg', name: 'Dagger', index: 'dagger', category: 'Weapon'),
        ],
      );
      await pumpAppItems(
        tester,
        location: '/characters/ch1',
        inventory: FakeInventoryRepository(),
        campaignItems: items,
      );
      await openInventoryItems(tester);
      await tapItems(tester, find.byKey(const Key('inventory-add')));

      await tester.enterText(find.byKey(const Key('item-search')), 'longsword');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(find.text('Longsword'), findsOneWidget);
      expect(find.text('Dagger'), findsNothing);
    });
    testWidgets('the origin filter asks for SRD or Campaign', (tester) async {
      final inventory = FakeInventoryRepository();
      final items = FakeCampaignItemsRepository(
        srd: [swordItems],
        homebrew: [const ItemSummary(id: 'hb', name: 'Espada de la mina', category: 'Weapon')],
      );
      await pumpAppItems(
        tester,
        location: '/characters/ch1',
        inventory: inventory,
        campaignItems: items,
      );
      await openInventoryItems(tester);
      await tapItems(tester, find.byKey(const Key('inventory-add')));
      expect(find.text('Espada de la mina'), findsOneWidget);

      await tapItems(tester, find.text('SRD'));
      expect(items.sources.last, ItemSource.catalog);
      expect(find.text('Espada de la mina'), findsNothing);

      await tapItems(tester, find.text('Campaign'));
      expect(items.sources.last, ItemSource.homebrew);
      expect(find.text('Longsword'), findsNothing);
      expect(find.text('Espada de la mina'), findsOneWidget);
    });
    testWidgets('advanced with a template only sends the changed fields', (tester) async {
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

      await tapItems(tester, find.byKey(const Key('composer-pick')));
      await tapItems(tester, find.byKey(const Key('item-t-sword')));

      String textOf(String key) =>
          tester.widget<TextFormField>(find.byKey(Key(key))).controller!.text;
      expect(textOf('item-form-name'), 'Longsword');
      expect(textOf('item-form-damage-dice'), '1d8');
      expect(textOf('item-form-weight'), '3');

      await tester.ensureVisible(find.byKey(const Key('item-form-damage-dice')));
      await tester.enterText(find.byKey(const Key('item-form-damage-dice')), '1d10');
      await tapVisibleItems(tester, find.byKey(const Key('composer-submit')));

      final added = inventory.added.single;
      expect(added.templateId, 't-sword');
      expect(added.overrides.toJson(), {
        'system': {
          'damage': {'dice': '1d10'},
        },
      });
    });
  });
}

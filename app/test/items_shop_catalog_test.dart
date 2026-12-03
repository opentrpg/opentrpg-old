import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/items/data/models.dart';
import 'package:opentrpg_dnd5e/dnd5e_ui.dart';

import 'helpers/item_fakes.dart';
import 'items_fixtures.dart';

void main() {
  group('shops', () {
    FakeShopsRepository shopsOf(
      FakeInventoryRepository inventory, {
      bool isDm = false,
      List<Shop>? shops,
    }) => FakeShopsRepository(
      inventory: inventory,
      isDm: isDm,
      costByTemplate: const {'t-sword': 1500},
      shops:
          shops ??
          [
            shopItems(items: [shopItemItems()]),
          ],
    );
    testWidgets('the DM adds several catalog items filtering by category', (tester) async {
      final inventory = FakeInventoryRepository();
      final dmShops = shopsOf(inventory, isDm: true, shops: [shopItems()]);
      final catalog = FakeCampaignItemsRepository(
        srd: const [
          ItemSummary(
            id: 't-dagger',
            index: 'dagger',
            name: 'Dagger',
            category: 'Weapon',
            subcategory: 'Simple Melee',
            costCp: 200,
          ),
          ItemSummary(
            id: 't-sword',
            index: 'longsword',
            name: 'Longsword',
            category: 'Weapon',
            subcategory: 'Martial Melee',
            costCp: 1500,
          ),
          ItemSummary(id: 't-rope', name: 'Rope', category: 'AdventuringGear', costCp: 100),
        ],
      );
      await pumpAppItems(
        tester,
        location: '/campaigns/c1/shops/s1',
        inventory: inventory,
        shops: dmShops,
        campaignItems: catalog,
        role: CampaignRole.dm,
      );
      await tapItems(tester, find.byKey(const Key('shop-add-catalog')));
      expect(find.text('Add from catalog'), findsOneWidget);
      expect(find.text('Weapon · 15 gp'), findsOneWidget);

      await tapItems(tester, find.byKey(const Key('shop-catalog-filter-simpleWeapons')));
      expect(catalog.queries.last, (
        category: 'Weapon',
        subcategory: 'Simple',
        indexes: null,
        magic: false,
        rarity: null,
        sort: null,
      ));
      expect(find.text('Dagger'), findsOneWidget);
      expect(find.text('Espada larga'), findsNothing);
      await tapItems(tester, find.byKey(const Key('shop-catalog-item-t-dagger')));

      await tapItems(tester, find.byKey(const Key('shop-catalog-filter-martialWeapons')));
      await tapItems(tester, find.byKey(const Key('shop-catalog-item-t-sword')));
      expect(find.text('Add 2 items'), findsOneWidget);
      await tapItems(tester, find.byKey(const Key('shop-catalog-submit')));

      final added = dmShops.bulkAdds.single;
      expect(added.map((i) => (i.templateId, i.priceCp)), [('t-dagger', null), ('t-sword', null)]);
      expect(find.text('2 items added to the shop.'), findsOneWidget);
      expect(dmShops.shops.single.items, hasLength(2));
    });
    testWidgets('a predefined shop selects its batch by index', (tester) async {
      final inventory = FakeInventoryRepository();
      final dmShops = shopsOf(inventory, isDm: true, shops: [shopItems()]);
      final catalog = FakeCampaignItemsRepository(
        srd: const [
          ItemSummary(id: 't-acid', index: 'acid-vial', name: 'Acid (vial)', costCp: 2500),
          ItemSummary(
            id: 't-potion',
            index: 'potion-of-healing-common',
            name: 'Potion of Healing (Common)',
            category: 'MagicItem',
          ),
          ItemSummary(id: 't-sword', index: 'longsword', name: 'Longsword', costCp: 1500),
        ],
      );
      await pumpAppItems(
        tester,
        location: '/campaigns/c1/shops/s1',
        inventory: inventory,
        shops: dmShops,
        campaignItems: catalog,
        role: CampaignRole.dm,
      );
      await tapItems(tester, find.byKey(const Key('shop-add-catalog')));
      await tapItems(tester, find.byKey(const Key('shop-catalog-presets')));
      await tapItems(tester, find.byKey(const Key('shop-preset-alchemist')));

      final alchemist = const Dnd5eUi().shopPresets.singleWhere((p) => p.id == 'alchemist');
      expect(catalog.queries.last.indexes, alchemist.items.keys.toList());
      expect(find.text('Alchemist: 2 items selected.'), findsOneWidget);
      await tapItems(tester, find.byKey(const Key('shop-catalog-submit')));

      expect(dmShops.bulkAdds.single.map((i) => (i.templateId, i.priceCp)), [
        ('t-acid', null),
        ('t-potion', 5000),
      ]);
    });
  });
}

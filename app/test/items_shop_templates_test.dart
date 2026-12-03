import 'package:flutter/material.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/items/data/models.dart';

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
    testWidgets('the template picker filters with chips, shows prices and magic items in Spanish', (
      tester,
    ) async {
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
          ItemSummary(
            id: 't-bag',
            index: 'bag-of-holding',
            name: 'Bag of Holding',
            category: 'MagicItem',
            subcategory: 'Wondrous Items',
            raw: {'index': 'bag-of-holding', 'category': 'MagicItem', 'rarity': 'Uncommon'},
          ),
          ItemSummary(
            id: 't-plus',
            index: 'weapon-1',
            name: 'Weapon, +1',
            category: 'Weapon',
            subcategory: 'Weapon',
            raw: {'index': 'weapon-1', 'category': 'Weapon', 'rarity': 'Uncommon'},
          ),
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
      await tapItems(tester, find.byKey(const Key('shop-add-item')));
      await tapItems(tester, find.byKey(const Key('composer-pick')));

      expect(find.text('Bolsa de contención'), findsOneWidget);
      expect(find.text('Arma +1'), findsOneWidget);
      expect(find.text('Daga'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('item-price-t-sword')),
          matching: find.text('15 po'),
        ),
        findsOneWidget,
      );
      expect(find.text('4 objetos'), findsOneWidget);
      expect(
        tester.widget<TextButton>(find.byKey(const Key('item-filters-clear'))).onPressed,
        isNull,
      );

      await tapItems(tester, find.byKey(const Key('item-category-Weapon')));
      await tapItems(tester, find.byKey(const Key('item-subcategory-Martial')));
      expect(catalog.queries.last.category, 'Weapon');
      expect(catalog.queries.last.subcategory, 'Martial');
      expect(find.text('Espada larga'), findsOneWidget);
      expect(find.text('Daga'), findsNothing);
      expect(find.byKey(const Key('item-filter-rarities')), findsNothing);

      await tester.ensureVisible(find.byKey(const Key('item-category-magic')));
      await tester.pumpAndSettle();
      await tapItems(tester, find.byKey(const Key('item-category-magic')));
      expect(catalog.queries.last.magic, isTrue);
      expect(catalog.queries.last.category, isNull);
      expect(find.text('Arma +1'), findsOneWidget);
      await tapItems(tester, find.byKey(const Key('item-rarity-Uncommon')));
      expect(catalog.queries.last.rarity, 'Uncommon');
      await tapItems(tester, find.byKey(const Key('item-sort-price')));
      expect(catalog.queries.last.sort, 'price');

      await tapItems(tester, find.byKey(const Key('item-filters-clear')));
      expect(catalog.queries.last, (
        category: null,
        subcategory: null,
        indexes: null,
        magic: false,
        rarity: null,
        sort: null,
      ));
      expect(find.text('4 objetos'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('item-search')), 'contención');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(find.text('Bolsa de contención'), findsOneWidget);
      expect(find.text('Daga'), findsNothing);
      await tester.enterText(find.byKey(const Key('item-search')), 'bag of holding');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(find.text('Bolsa de contención'), findsOneWidget);
    });
  });
}

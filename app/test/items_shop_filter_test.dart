import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/items/data/models.dart';

import 'helpers/item_fakes.dart';
import 'items_fixtures.dart';

void main() {
  group('shop list filters', () {
    ShopItem item(String id, String name, int price, String category) => ShopItem(
      id: id,
      templateId: 't-$id',
      price: price,
      stock: null,
      effective: makeEffective(name: name, category: category, damageDice: null),
    );

    Future<void> pumpShop(WidgetTester tester) async {
      final inventory = FakeInventoryRepository(money: {'ch1': 1000});
      await pumpAppItems(
        tester,
        location: '/campaigns/c1/shops/s1',
        inventory: inventory,
        shops: FakeShopsRepository(
          inventory: inventory,
          shops: [
            shopItems(
              items: [
                item('a', 'Rope', 500, 'AdventuringGear'),
                item('b', 'Longsword', 1500, 'Weapon'),
                item('c', 'Plate', 150000, 'Armor'),
              ],
            ),
          ],
        ),
      );
    }

    testWidgets('the affordable chip counts and keeps what the buyer can pay', (tester) async {
      await pumpShop(tester);

      expect(
        find.descendant(
          of: find.byKey(const Key('shop-filter-affordable')),
          matching: find.text('Affordable 1'),
        ),
        findsOneWidget,
      );
      await tapItems(tester, find.byKey(const Key('shop-filter-affordable')));

      expect(find.text('Rope'), findsOneWidget);
      expect(find.text('Longsword'), findsNothing);
      expect(find.text('Plate'), findsNothing);
    });

    testWidgets('search and category chips narrow the list', (tester) async {
      await pumpShop(tester);

      await tester.enterText(find.byKey(const Key('shop-search')), 'SWORD');
      await tester.pumpAndSettle();
      expect(find.text('Longsword'), findsOneWidget);
      expect(find.text('Rope'), findsNothing);

      await tester.enterText(find.byKey(const Key('shop-search')), '');
      await tester.pumpAndSettle();
      await tapItems(tester, find.byKey(const Key('shop-filter-category-Armor')));
      expect(find.text('Plate'), findsOneWidget);
      expect(find.text('Rope'), findsNothing);

      await tester.enterText(find.byKey(const Key('shop-search')), 'zzz');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('shop-no-match')), findsOneWidget);
    });
  });
}

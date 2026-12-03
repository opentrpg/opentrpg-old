import 'package:material_ui/material_ui.dart' hide Page;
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
    testWidgets('the DM adds an item to the shop with price and stock', (tester) async {
      final inventory = FakeInventoryRepository();
      final dmShops = shopsOf(inventory, isDm: true, shops: [shopItems()]);
      await pumpAppItems(
        tester,
        location: '/campaigns/c1/shops/s1',
        inventory: inventory,
        shops: dmShops,
        role: CampaignRole.dm,
      );
      expect(find.byKey(const Key('shop-open-switch')), findsOneWidget);

      await tapItems(tester, find.byKey(const Key('shop-add-item')));
      await tester.enterText(find.byKey(const Key('item-form-name')), 'Antorcha');
      await tester.enterText(find.byKey(const Key('composer-price')), '0,5');
      await tester.enterText(find.byKey(const Key('composer-stock')), '10');
      await tapVisibleItems(tester, find.byKey(const Key('composer-submit')));

      final item = dmShops.shops.single.items.single;
      expect(item.priceCp, 50);
      expect(item.stock, 10);
      expect(find.text('Item added to the shop.'), findsOneWidget);
      expect(find.text('Antorcha'), findsOneWidget);
    });
    testWidgets('choosing a template for the shop makes the price the list price', (tester) async {
      final inventory = FakeInventoryRepository();
      final dmShops = shopsOf(inventory, isDm: true, shops: [shopItems()]);
      await pumpAppItems(
        tester,
        location: '/campaigns/c1/shops/s1',
        inventory: inventory,
        shops: dmShops,
        role: CampaignRole.dm,
      );
      await tapItems(tester, find.byKey(const Key('shop-add-item')));
      await tapItems(tester, find.byKey(const Key('composer-pick')));
      await tapItems(tester, find.byKey(const Key('item-t-sword')));

      expect(
        tester.widget<TextFormField>(find.byKey(const Key('composer-price'))).controller!.text,
        '15',
      );
    });
  });
}

import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/items/data/models.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';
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
    testWidgets('with two characters the header picks who buys', (tester) async {
      final inventory = FakeInventoryRepository(money: {'ch1': 100, 'ch2': 2000});
      await pumpAppItems(
        tester,
        location: '/campaigns/c1/shops/s1',
        inventory: inventory,
        shops: shopsOf(inventory),
        characters: [
          makeCharacterJson(status: 'Active'),
          makeCharacterJson(id: 'ch2', name: 'Brenna', status: 'Active'),
        ],
      );
      FilledButton buy() => tester.widget<FilledButton>(find.byKey(const Key('shop-buy-si1')));
      expect(find.text('You buy with '), findsOneWidget);
      expect(buy().onPressed, isNull);

      await tapItems(tester, find.byKey(const Key('shop-buyer')));
      await tapItems(tester, find.byKey(const Key('shop-buyer-ch2')).last);
      expect(find.text('You have 2 pp'), findsOneWidget);
      expect(buy().onPressed, isNotNull);
      expect(find.byKey(const Key('shop-item-short-si1')), findsNothing);

      await tapItems(tester, find.byKey(const Key('shop-buy-si1')));
      expect(find.text('Brenna is buying'), findsOneWidget);
      await tapItems(tester, find.byKey(const Key('buy-confirm')));
      expect(inventory.money['ch2'], 1500);
      expect(inventory.money['ch1'], 100);
      expect(find.text('You have 1 pp 5 gp'), findsOneWidget);
    });
    testWidgets('buying in a closed shop shows "La tienda está cerrada"', (tester) async {
      final inventory = FakeInventoryRepository(money: {'ch1': 1550});
      final shops = shopsOf(inventory)..buyError = dioError(409);
      await pumpAppItems(
        tester,
        location: '/campaigns/c1/shops/s1',
        inventory: inventory,
        shops: shops,
      );
      await tapItems(tester, find.byKey(const Key('shop-buy-si1')));
      await tapItems(tester, find.byKey(const Key('buy-confirm')));
      expect(find.text('The shop is closed'), findsOneWidget);
    });
    testWidgets('the DM sees the shop switch and the player does not', (tester) async {
      final inventory = FakeInventoryRepository();
      final dmShops = shopsOf(
        inventory,
        isDm: true,
        shops: [
          shopItems(),
          shopItems(id: 's2', name: 'Botica', isOpen: false),
        ],
      );
      await pumpAppItems(
        tester,
        location: '/campaigns/c1',
        inventory: inventory,
        shops: dmShops,
        role: CampaignRole.dm,
      );
      await openGeneralSection(tester, 'shops');
      expect(find.byKey(const Key('shop-switch-s1')), findsOneWidget);
      expect(find.byKey(const Key('shop-switch-s2')), findsOneWidget);
      expect(find.byKey(const Key('shops-new')), findsOneWidget);

      await tapItems(tester, find.byKey(const Key('shop-switch-s2')));
      expect(dmShops.toggles.single, (shopId: 's2', isOpen: true));
      expect(tester.widget<Switch>(find.byKey(const Key('shop-switch-s2'))).value, isTrue);
    });
    testWidgets('the player only sees open shops and no switch', (tester) async {
      final inventory = FakeInventoryRepository();
      await pumpAppItems(
        tester,
        location: '/campaigns/c1',
        inventory: inventory,
        shops: shopsOf(
          inventory,
          shops: [
            shopItems(),
            shopItems(id: 's2', name: 'Botica', isOpen: false),
          ],
        ),
      );
      await openGeneralSection(tester, 'shops');
      expect(find.text('Armería'), findsOneWidget);
      expect(find.text('Botica'), findsNothing);
      expect(find.byType(Switch), findsNothing);
      expect(find.byKey(const Key('shops-new')), findsNothing);
    });
    testWidgets('the DM creates a shop', (tester) async {
      final inventory = FakeInventoryRepository();
      final dmShops = shopsOf(inventory, isDm: true, shops: []);
      await pumpAppItems(
        tester,
        location: '/campaigns/c1',
        inventory: inventory,
        shops: dmShops,
        role: CampaignRole.dm,
      );
      await openGeneralSection(tester, 'shops');
      await tapItems(tester, find.byKey(const Key('shops-new')));
      await tester.enterText(find.byKey(const Key('shop-name')), 'Herrería');
      await tester.enterText(find.byKey(const Key('shop-buyback')), '40');
      await tapItems(tester, find.byKey(const Key('shop-form-submit')));

      expect(find.text('Shop created.'), findsOneWidget);
      expect(dmShops.shops.single.name, 'Herrería');
      expect(dmShops.shops.single.buybackPercent, 40);
    });
  });
}

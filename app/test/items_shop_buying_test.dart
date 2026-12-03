import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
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
    testWidgets('buying deducts the shown money and the stock', (tester) async {
      final inventory = FakeInventoryRepository(money: {'ch1': 1550});
      await pumpAppItems(
        tester,
        location: '/campaigns/c1/shops/s1',
        inventory: inventory,
        shops: shopsOf(inventory),
      );

      expect(find.text('Rope'), findsOneWidget);
      expect(find.byKey(const Key('shop-item-info-si1')), findsOneWidget);
      expect(find.text('5 gp · Stock 3'), findsOneWidget);
      expect(find.text('You have 1 pp 5 gp 5 sp'), findsOneWidget);

      await tapItems(tester, find.byKey(const Key('shop-buy-si1')));
      expect(find.text('Available money: 1 pp 5 gp 5 sp'), findsOneWidget);
      expect(find.text('Total: 5 gp'), findsOneWidget);
      expect(find.textContaining(RegExp(r'\b(po|pc|pe|ppt)\b')), findsNothing);
      await tapItems(tester, find.byKey(const Key('buy-plus')));
      expect(find.text('Total: 10 gp'), findsOneWidget);
      await tapItems(tester, find.byKey(const Key('buy-minus')));
      await tapItems(tester, find.byKey(const Key('buy-confirm')));

      expect(find.textContaining('Purchase completed: Rope ×1 for 5 gp'), findsOneWidget);
      expect(find.text('You have 1 pp 5 sp'), findsOneWidget);
      expect(find.text('5 gp · Stock 2'), findsOneWidget);
      expect(inventory.money['ch1'], 1050);
    });
    testWidgets('the dialog says what money is left after the purchase', (tester) async {
      final inventory = FakeInventoryRepository(money: {'ch1': 1050});
      await pumpAppItems(
        tester,
        location: '/campaigns/c1/shops/s1',
        inventory: inventory,
        shops: shopsOf(inventory),
      );
      await tapItems(tester, find.byKey(const Key('shop-buy-si1')));
      expect(find.text('Left after: 5 gp 5 sp'), findsOneWidget);
      await tapItems(tester, find.byKey(const Key('buy-plus')));
      expect(find.text('Left after: 5 sp'), findsOneWidget);
      await tapItems(tester, find.byKey(const Key('buy-plus')));
      expect(find.byKey(const Key('buy-left-after')), findsNothing);
      expect(find.byKey(const Key('buy-insufficient')), findsOneWidget);
    });
    testWidgets('the buy dialog names the item as its row does', (tester) async {
      final inventory = FakeInventoryRepository(money: {'ch1': 1550});
      await pumpAppItems(
        tester,
        location: '/campaigns/c1/shops/s1',
        inventory: inventory,
        shops: shopsOf(inventory),
        systems: const [_TranslatingUi()],
      );

      expect(find.text('Cuerda'), findsOneWidget);
      await tapItems(tester, find.byKey(const Key('shop-buy-si1')));
      expect(find.text('Buy Cuerda'), findsOneWidget);
    });
    testWidgets('an unlimited shop shows ∞', (tester) async {
      final inventory = FakeInventoryRepository(money: {'ch1': 1550});
      await pumpAppItems(
        tester,
        location: '/campaigns/c1/shops/s1',
        inventory: inventory,
        shops: shopsOf(
          inventory,
          shops: [
            shopItems(items: [shopItemItems(stock: null)]),
          ],
        ),
      );
      expect(find.text('5 gp · Stock ∞'), findsOneWidget);
    });
    testWidgets('without money, "Comprar" is disabled and a tap explains why', (tester) async {
      final inventory = FakeInventoryRepository(money: {'ch1': 100});
      final shops = shopsOf(inventory);
      await pumpAppItems(
        tester,
        location: '/campaigns/c1/shops/s1',
        inventory: inventory,
        shops: shops,
      );
      final buy = tester.widget<FilledButton>(find.byKey(const Key('shop-buy-si1')));
      expect(buy.onPressed, isNull);
      expect(find.text('You are missing 4\u00A0gp'), findsOneWidget);

      await tester.tap(find.byKey(const Key('shop-buy-si1')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('buy-quantity')), findsNothing);
      expect(find.text('Thorin has 1 gp and this costs 5 gp: short by 4 gp.'), findsOneWidget);
      expect(inventory.money['ch1'], 100);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });
    testWidgets('the dialog does not allow buying more than affordable', (tester) async {
      final inventory = FakeInventoryRepository(money: {'ch1': 700});
      await pumpAppItems(
        tester,
        location: '/campaigns/c1/shops/s1',
        inventory: inventory,
        shops: shopsOf(inventory),
      );
      await tapItems(tester, find.byKey(const Key('shop-buy-si1')));
      expect(find.text('Thorin is buying'), findsOneWidget);
      await tapItems(tester, find.byKey(const Key('buy-plus')));
      expect(find.byKey(const Key('buy-insufficient')), findsOneWidget);
      expect(tester.widget<FilledButton>(find.byKey(const Key('buy-confirm'))).onPressed, isNull);
      await tapItems(tester, find.byKey(const Key('buy-minus')));
      expect(
        tester.widget<FilledButton>(find.byKey(const Key('buy-confirm'))).onPressed,
        isNotNull,
      );
    });
  });
}

class _TranslatingUi extends Dnd5eUi {
  const _TranslatingUi();

  @override
  String itemDisplayName(String name, {String? index, Map<String, dynamic>? raw}) =>
      name == 'Rope' ? 'Cuerda' : name;
}

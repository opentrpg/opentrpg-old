import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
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
    testWidgets('stash transactions show the type and who made them', (tester) async {
      final inventory = FakeInventoryRepository();
      final shops = FakeShopsRepository(inventory: inventory)
        ..history.addAll([
          Transaction(
            id: 'tx1',
            type: TransactionType.stashGoldAdd,
            itemName: 'Oro añadido al alijo',
            totalCp: 1000,
            actorDisplayName: 'Dueña Demo',
            at: DateTime(2026, 3, 14, 10, 30),
          ),
          const Transaction(
            id: 'tx2',
            type: TransactionType.stashTake,
            itemName: 'Longsword',
            characterName: 'Thorin',
            actorDisplayName: 'Usuario Demo',
          ),
          const Transaction(
            id: 'tx3',
            type: TransactionType.stashGoldSplit,
            itemName: 'Reparto del oro del grupo',
            characterName: 'Thorin',
            totalCp: 250,
            actorDisplayName: 'Dueña Demo',
          ),
        ]);
      await pumpAppItems(
        tester,
        location: '/campaigns/c1/transactions',
        inventory: inventory,
        shops: shops,
      );

      expect(find.text('Oro añadido al alijo'), findsOneWidget);
      expect(find.text('10 gp'), findsOneWidget);
      expect(find.text('Party gold · by Dueña Demo · 3/14/2026 10:30'), findsOneWidget);
      expect(find.text('Longsword ×1'), findsOneWidget);
      expect(find.text('Taken from the loot · Thorin · by Usuario Demo'), findsOneWidget);
      expect(find.text('+2 gp 5 sp'), findsOneWidget);
    });
    testWidgets('transactions are listed with their amount', (tester) async {
      final inventory = FakeInventoryRepository(money: {'ch1': 1550});
      final shops = shopsOf(inventory);
      await pumpAppItems(
        tester,
        location: '/campaigns/c1/shops/s1',
        inventory: inventory,
        shops: shops,
      );
      await tapItems(tester, find.byKey(const Key('shop-buy-si1')));
      await tapItems(tester, find.byKey(const Key('buy-confirm')));

      await tapItems(tester, find.byKey(const Key('shop-transactions')));
      expect(find.text('Rope ×1'), findsOneWidget);
      expect(find.text('-5 gp'), findsOneWidget);
      expect(find.textContaining('Thorin · Armería'), findsOneWidget);
    });
  });
}

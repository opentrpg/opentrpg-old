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
    testWidgets('selling shows the amount calculated from the buyback', (tester) async {
      final inventory = FakeInventoryRepository(
        money: {'ch1': 100},
        items: {
          'ch1': [makeCharacterItem(id: 'sw', quantity: 2)],
        },
      );
      await pumpAppItems(
        tester,
        location: '/characters/ch1',
        inventory: inventory,
        shops: shopsOf(inventory),
      );
      await openInventoryItems(tester);

      await menuItems(tester, 'sw', 'Sell');
      expect(find.byKey(const Key('sell-payout')), findsOneWidget);
      expect(find.textContaining('You will receive 7 gp 5 sp'), findsOneWidget);
      expect(find.textContaining('50 % of 15 gp'), findsOneWidget);

      await tapItems(tester, find.byKey(const Key('sell-plus')));
      expect(find.textContaining('You will receive 15 gp'), findsOneWidget);
      await tapItems(tester, find.byKey(const Key('sell-minus')));
      await tapItems(tester, find.byKey(const Key('sell-confirm')));

      expect(find.textContaining('Sale completed: you receive 7 gp 5 sp'), findsOneWidget);
      expect(inventory.money['ch1'], 850);
      expect(find.text('8 gp 5 sp'), findsOneWidget);
      expect(find.text('×1'), findsOneWidget);
    });
    testWidgets('selling without open shops says so', (tester) async {
      final inventory = FakeInventoryRepository(
        items: {
          'ch1': [makeCharacterItem(id: 'sw')],
        },
      );
      await pumpAppItems(
        tester,
        location: '/characters/ch1',
        inventory: inventory,
        shops: shopsOf(inventory, shops: [shopItems(isOpen: false)]),
      );
      await openInventoryItems(tester);
      await menuItems(tester, 'sw', 'Sell');
      expect(find.byKey(const Key('sell-no-shops')), findsOneWidget);
      expect(tester.widget<FilledButton>(find.byKey(const Key('sell-confirm'))).onPressed, isNull);
    });
    testWidgets('an attuned item cannot be sold', (tester) async {
      final inventory = FakeInventoryRepository(
        items: {
          'ch1': [makeCharacterItem(id: 'sw', attuned: true)],
        },
      );
      await pumpAppItems(
        tester,
        location: '/characters/ch1',
        inventory: inventory,
        shops: shopsOf(inventory),
      );
      await openInventoryItems(tester);
      await menuItems(tester, 'sw', 'Sell');
      expect(find.byKey(const Key('sell-attuned')), findsOneWidget);
      expect(tester.widget<FilledButton>(find.byKey(const Key('sell-confirm'))).onPressed, isNull);
    });
    test('stash transactions are read with their actor and without a shop', () {
      final t = Transaction.fromJson({
        'id': 'tx9',
        'shopId': null,
        'shopName': null,
        'characterId': 'ch1',
        'characterName': 'Thorin',
        'actorUserId': 'owner',
        'actorDisplayName': 'Dueña Demo',
        'type': 'StashGoldSplit',
        'itemName': 'Reparto del oro del grupo',
        'quantity': 1,
        'totalCp': 250,
        'at': '2026-10-01T20:00:00Z',
      });
      expect(t.type, TransactionType.stashGoldSplit);
      expect(t.shopId, isNull);
      expect(t.shopName, '');
      expect(t.actorDisplayName, 'Dueña Demo');
      expect(TransactionType.fromApi('StashTake'), TransactionType.stashTake);
      expect(TransactionType.fromApi('StashReturn'), TransactionType.stashReturn);
      expect(TransactionType.fromApi('StashAdd'), TransactionType.stashAdd);
      expect(TransactionType.fromApi('StashRemove'), TransactionType.stashRemove);
      expect(TransactionType.fromApi('StashGoldAdd'), TransactionType.stashGoldAdd);
    });
  });
}

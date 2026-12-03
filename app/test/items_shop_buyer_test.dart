import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';
import 'helpers/item_fakes.dart';
import 'items_fixtures.dart';
import 'player_session_fixtures.dart';

void main() {
  final characters = [
    makeCharacterJson(status: 'Active', combat: makeCombatJson()),
    makeCharacterJson(id: 'ch3', name: 'Brom', status: 'Active', combat: makeCombatJson()),
  ];

  FakeShopsRepository shopsOf(FakeInventoryRepository inventory) => FakeShopsRepository(
    inventory: inventory,
    shops: [
      shopItems(items: [shopItemItems()]),
    ],
  );

  group('shop buyer', () {
    testWidgets('the shop buys with the character the session was showing', (tester) async {
      final inventory = FakeInventoryRepository(money: {'ch1': 2000, 'ch3': 900});
      await pumpRealApp(
        tester,
        location: '/campaigns/c1/player',
        fakes: AppFakes(
          campaigns: FakeCampaignsRepository(
            campaigns: [makeCampaign(myRole: CampaignRole.player)],
          ),
          characters: FakeCharactersRepository(characters: characters),
          inventory: inventory,
          shops: shopsOf(inventory),
        ),
      );
      await tapAndSettle(tester, find.byKey(const Key('player-character-select')));
      await tapAndSettle(tester, find.text('Brom · Fighter 3').last);
      await openDetailView(tester);
      await tapAndSettle(tester, find.byKey(const Key('player-shop-s1')));

      expect(
        find.descendant(of: find.byKey(const Key('shop-buyer')), matching: find.text('Brom')),
        findsOneWidget,
      );
      expect(find.text('You have 9 gp'), findsOneWidget);
      await tapAndSettle(tester, find.byKey(const Key('shop-buy-si1')));
      expect(find.text('Brom is buying'), findsOneWidget);
      await tapAndSettle(tester, find.byKey(const Key('buy-confirm')));
      expect(inventory.money['ch3'], 400);
      expect(inventory.money['ch1'], 2000);
    });

    testWidgets('the picker shows class and level and switching changes who pays', (tester) async {
      final inventory = FakeInventoryRepository(money: {'ch1': 2000, 'ch3': 900});
      await pumpAppItems(
        tester,
        location: '/campaigns/c1/shops/s1?character=ch1',
        inventory: inventory,
        shops: shopsOf(inventory),
        characters: characters,
      );
      expect(find.text('You have 20 gp'), findsOneWidget);
      await tapItems(tester, find.byKey(const Key('shop-buyer')));
      expect(
        find.descendant(
          of: find.byKey(const Key('shop-buyer-ch3')).last,
          matching: find.text('Human · Fighter 3 · Level 3'),
        ),
        findsOneWidget,
      );
      await tapItems(tester, find.text('Brom').last);
      expect(find.text('You have 9 gp'), findsOneWidget);
      await tapItems(tester, find.byKey(const Key('shop-buy-si1')));
      await tapItems(tester, find.byKey(const Key('buy-confirm')));
      expect(inventory.money['ch3'], 400);
      expect(inventory.money['ch1'], 2000);
    });

    testWidgets('without a character in the link the last sheet you opened buys', (tester) async {
      final inventory = FakeInventoryRepository(money: {'ch1': 2000, 'ch3': 900});
      await pumpAppItems(
        tester,
        location: '/characters/ch3',
        inventory: inventory,
        shops: shopsOf(inventory),
        characters: characters,
      );
      GoRouter.of(tester.element(find.byType(Scaffold).first)).push('/campaigns/c1/shops/s1');
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: find.byKey(const Key('shop-buyer')), matching: find.text('Brom')),
        findsOneWidget,
      );
    });

    testWidgets('with one character the header still names who buys', (tester) async {
      final inventory = FakeInventoryRepository(money: {'ch1': 2000});
      await pumpAppItems(
        tester,
        location: '/campaigns/c1/shops/s1',
        inventory: inventory,
        shops: shopsOf(inventory),
      );
      expect(find.byKey(const Key('shop-buyer')), findsNothing);
      expect(find.text('You buy with '), findsOneWidget);
      expect(find.byKey(const Key('shop-buyer-name')), findsOneWidget);
      expect(find.text('Thorin'), findsOneWidget);
    });
  });
}

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/app_pump.dart';
import 'helpers/item_fakes.dart';
import 'helpers/party_fakes.dart';
import 'player_session_fixtures.dart';

void main() {
  group('My session', () {
    testWidgets('the inbox marks a message as read when it is opened', (tester) async {
      final messages = FakeMessagesRepository(
        messages: [
          makeMessage(),
          makeMessage(id: 'm2', body: 'Mensaje antiguo', read: true),
        ],
      );
      await pumpPlayerSession(tester, messages: messages);

      final navBadge = tester.widget<Badge>(find.byKey(const Key('nav-player-badge')));
      expect(navBadge.isLabelVisible, isTrue);

      await openDetailView(tester);
      final badge = find.byKey(const Key('messages-unread-badge'));
      expect(tester.widget<Badge>(badge).isLabelVisible, isTrue);
      expect(find.descendant(of: badge, matching: find.text('1')), findsOneWidget);

      await tapAndSettle(tester, find.byKey(const Key('message-m1')));
      expect(find.byKey(const Key('message-body-view')), findsOneWidget);
      expect(messages.marked, ['m1']);
      await tapAndSettle(tester, find.byKey(const Key('message-close')));

      expect(tester.widget<Badge>(badge).isLabelVisible, isFalse);
      expect(
        tester.widget<Badge>(find.byKey(const Key('nav-player-badge'))).isLabelVisible,
        isFalse,
      );

      await tapAndSettle(tester, find.byKey(const Key('message-m2')));
      expect(messages.marked, ['m1']);
    });

    testWidgets('taking from the loot only if the campaign allows it', (tester) async {
      final inventory = FakeInventoryRepository(
        items: {
          'ch1': [swordItem],
        },
      );
      final stash = FakeStashRepository(
        inventory: inventory,
        items: [makeStashItem(name: 'Gem', category: 'Other', quantity: 3)],
        playersCanTake: true,
      );
      await pumpPlayerSession(tester, inventory: inventory, stash: stash, playersCanTake: true);
      await openDetailView(tester);

      await tapAndSettle(tester, find.byKey(const Key('stash-take-st1')));
      await tapAndSettle(tester, find.byKey(const Key('quantity-plus')));
      await tapAndSettle(tester, find.byKey(const Key('quantity-confirm')));

      expect(stash.taken.single, (itemId: 'st1', characterId: 'ch1', quantity: 2));
      expect(find.text('×1'), findsOneWidget);
    });

    testWidgets('without permission there is no Take or Return to the party button', (
      tester,
    ) async {
      await pumpPlayerSession(tester, stash: FakeStashRepository(items: [makeStashItem()]));
      await openDetailView(tester);

      expect(find.byKey(const Key('stash-item-st1')), findsOneWidget);
      expect(find.byKey(const Key('stash-take-st1')), findsNothing);

      await openDetailTab(tester, 'tab-inventory');
      await tapAndSettle(tester, find.byKey(const Key('inv-menu-rope')));
      expect(find.text('Return to the party'), findsNothing);
    });

    testWidgets('from the inventory an item is returned to the party', (tester) async {
      final inventory = FakeInventoryRepository(
        items: {
          'ch1': [ropeItem],
        },
      );
      final stash = FakeStashRepository(inventory: inventory, playersCanTake: true);
      await pumpPlayerSession(tester, inventory: inventory, stash: stash, playersCanTake: true);
      await openDetailView(tester);
      await openDetailTab(tester, 'tab-inventory');

      await tapAndSettle(tester, find.byKey(const Key('inv-menu-rope')));
      await tapAndSettle(tester, find.text('Return to the party'));
      await tapAndSettle(tester, find.byKey(const Key('quantity-confirm')));

      expect(stash.returned.single, (characterId: 'ch1', characterItemId: 'rope', quantity: 1));
      expect(find.text('Returned to the party loot.'), findsOneWidget);
      expect(find.byKey(const Key('inv-item-rope')), findsNothing);
    });
  });
}

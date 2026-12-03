import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/items/data/models.dart';

import 'helpers/app_pump.dart';
import 'helpers/fakes.dart';
import 'helpers/item_fakes.dart';
import 'helpers/party_fakes.dart';
import 'campaign_modes_fixtures.dart';

void main() {
  group('DM table loot and shops', () {
    testWidgets('the loot: gold, splitting and giving an item to a character', (tester) async {
      final inventory = FakeInventoryRepository();
      final stash = FakeStashRepository(
        inventory: inventory,
        copperPieces: 1000,
        items: [makeStashItem(quantity: 2)],
      );
      await pumpRealApp(
        tester,
        location: '/campaigns/c1/dm',
        fakes: buildCampaignFakes(
          party: buildPartyRepository(),
          stash: stash,
          inventory: inventory,
        ),
      );

      expect(find.text('1 pp'), findsOneWidget);
      await tapAndSettle(tester, find.byKey(const Key('stash-gold-add')));
      await tester.enterText(find.byKey(const Key('stash-gold-amount')), '5');
      await tapAndSettle(tester, find.byKey(const Key('stash-gold-confirm')));
      expect(stash.goldChanges, [500]);
      expect(find.text('1 pp 5 gp'), findsOneWidget);

      await tapAndSettle(tester, find.byKey(const Key('stash-menu-st1')));
      await tapAndSettle(tester, find.text('Give to…'));
      await tapAndSettle(tester, find.byKey(const Key('pick-character-ch2')));
      await tapAndSettle(tester, find.byKey(const Key('pick-characters-confirm')));
      await tapAndSettle(tester, find.byKey(const Key('quantity-minus')));
      await tapAndSettle(tester, find.byKey(const Key('quantity-confirm')));
      expect(stash.taken.single, (itemId: 'st1', characterId: 'ch2', quantity: 1));
      expect(inventory.items['ch2']!.single.effective.name, 'Longsword');
      expect(find.byKey(const Key('stash-qty-st1')), findsOneWidget);

      await tapAndSettle(tester, find.byKey(const Key('stash-gold-split')));
      await tapAndSettle(tester, find.byKey(const Key('pick-character-ch2')));
      await tapAndSettle(tester, find.byKey(const Key('pick-characters-confirm')));
      expect(stash.splits.single, ['ch1']);
      expect(find.text('0 cp'), findsOneWidget);
    });

    testWidgets('the DM adds catalog loot and lets players take it', (tester) async {
      final stash = FakeStashRepository();
      final fakes = AppFakes(
        campaigns: FakeCampaignsRepository(campaigns: [makeCampaign()]),
        stash: stash,
        campaignItems: FakeCampaignItemsRepository(
          srd: [const ItemSummary(id: 't-rope', name: 'Rope', category: 'AdventuringGear')],
        ),
      );
      await pumpRealApp(tester, location: '/campaigns/c1/dm', fakes: fakes);

      expect(find.byKey(const Key('stash-empty')), findsOneWidget);
      await tapAndSettle(tester, find.byKey(const Key('stash-add')));
      await tapAndSettle(tester, find.text('Rope'));
      await tester.enterText(find.byKey(const Key('stash-add-quantity')), '3');
      await tester.pump();
      await tapAndSettle(tester, find.byKey(const Key('stash-add-submit')));
      expect(stash.added.single.templateId, 't-rope');
      expect(stash.added.single.quantity, 3);
      expect(find.byKey(const Key('stash-item-st1')), findsOneWidget);

      await tapAndSettle(tester, find.byKey(const Key('stash-players-can-take')));
      expect(fakes.campaigns.campaigns.single.playersCanTakeFromStash, isTrue);
    });

    testWidgets('a shop switch opens or closes it', (tester) async {
      final inventory = FakeInventoryRepository();
      final shops = FakeShopsRepository(
        inventory: inventory,
        isDm: true,
        shops: [const Shop(id: 's1', name: 'Armería', isOpen: false, buybackPercent: 50)],
      );
      await pumpRealApp(
        tester,
        location: '/campaigns/c1/dm',
        fakes: buildCampaignFakes(shops: shops, inventory: inventory),
      );

      expect(find.text('Closed'), findsOneWidget);
      await tapAndSettle(tester, find.byKey(const Key('dm-shop-s1')));
      expect(shops.toggles.single, (shopId: 's1', isOpen: true));
      expect(find.text('Open'), findsOneWidget);
    });
  });
}

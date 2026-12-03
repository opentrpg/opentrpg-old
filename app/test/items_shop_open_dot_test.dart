import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';
import 'helpers/item_fakes.dart';
import 'items_fixtures.dart';
import 'player_session_fixtures.dart';

void main() {
  Future<void> pump(WidgetTester tester, String location, {required bool open}) {
    final inventory = FakeInventoryRepository(money: {'ch1': 2000});
    return pumpRealApp(
      tester,
      location: location,
      fakes: AppFakes(
        campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: CampaignRole.player)]),
        characters: FakeCharactersRepository(
          characters: [makeCharacterJson(status: 'Active', combat: makeCombatJson())],
        ),
        inventory: inventory,
        shops: FakeShopsRepository(
          inventory: inventory,
          shops: [
            shopItems(isOpen: open, items: [shopItemItems()]),
          ],
        ),
      ),
    );
  }

  bool dot(WidgetTester tester, String key) =>
      tester.widget<Badge>(find.byKey(Key(key))).isLabelVisible;

  group('open shop dot', () {
    testWidgets('the shops entry of General carries a dot while a shop is open', (tester) async {
      await pump(tester, '/campaigns/c1/general', open: true);
      expect(dot(tester, 'general-shops-dot'), isTrue);
      expect(dot(tester, 'general-lore-dot'), isFalse);
    });

    testWidgets('no dot on the shops entry when every shop is closed', (tester) async {
      await pump(tester, '/campaigns/c1/general', open: false);
      expect(dot(tester, 'general-shops-dot'), isFalse);
    });

    testWidgets('each open shop in the list carries a dot', (tester) async {
      await pump(tester, '/campaigns/c1/general/shops', open: true);
      expect(find.byKey(const Key('shop-open-dot-s1')), findsOneWidget);
    });

    testWidgets('the open shops card of My session carries a dot', (tester) async {
      await pump(tester, '/campaigns/c1/player', open: true);
      await openDetailView(tester);
      expect(dot(tester, 'player-shops-dot'), isTrue);
      final badge = tester.widget<Badge>(find.byKey(const Key('player-shops-dot')));
      final context = tester.element(find.byKey(const Key('player-shops-dot')));
      expect(badge.backgroundColor, Theme.of(context).colorScheme.primary);
    });
  });
}

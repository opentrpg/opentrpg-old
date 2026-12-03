import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

import 'helpers/item_fakes.dart';
import 'items_fixtures.dart';

void main() {
  group('inventory', () {
    testWidgets('editing money sends the delta in copper; an Active player sees the notice', (
      tester,
    ) async {
      final inventory = FakeInventoryRepository(money: {'ch1': 1000}, requiresApproval: true);
      await pumpAppItems(tester, location: '/characters/ch1', inventory: inventory);
      await openInventoryItems(tester);

      await tapItems(tester, find.byKey(const Key('inventory-money-edit')));
      await tester.enterText(find.byKey(const Key('money-delta')), '-2,5');
      await tester.enterText(find.byKey(const Key('money-reason')), 'Limosna');
      await tapItems(tester, find.byKey(const Key('money-submit')));

      expect(inventory.moneyChanges.single, (deltaCp: -250, reason: 'Limosna'));
      expect(find.textContaining('Sent to the DM'), findsOneWidget);
    });
    testWidgets('the DM applies the money adjustment directly', (tester) async {
      final inventory = FakeInventoryRepository(money: {'ch1': 1000});
      await pumpAppItems(
        tester,
        location: '/characters/ch1',
        inventory: inventory,
        role: CampaignRole.dm,
      );
      await openInventoryItems(tester);

      await tapItems(tester, find.byKey(const Key('inventory-money-edit')));
      await tester.enterText(find.byKey(const Key('money-delta')), '5');
      await tester.enterText(find.byKey(const Key('money-reason')), 'Recompensa');
      await tapItems(tester, find.byKey(const Key('money-submit')));

      expect(find.text('Money updated.'), findsOneWidget);
      expect(find.text('1 pp 5 gp'), findsOneWidget);
    });
  });
}

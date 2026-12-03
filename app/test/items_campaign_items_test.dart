import 'package:flutter/material.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/items/data/campaign_items_repository.dart';
import 'package:opentrpg_core/features/items/data/models.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart' hide Page;

import 'helpers/app_pump.dart';
import 'helpers/fakes.dart';
import 'helpers/item_fakes.dart';
import 'items_fixtures.dart';

void main() {
  group('campaign items', () {
    testWidgets('the tab lists SRD and campaign items with the switch visible', (tester) async {
      final inventory = FakeInventoryRepository();
      final items = FakeCampaignItemsRepository(
        srd: [const ItemSummary(id: 'srd1', name: 'Dagger', category: 'Weapon', source: 'srd')],
        homebrew: [
          const ItemSummary(id: 'hb1', name: 'Amuleto', category: 'MagicItem', source: 'homebrew'),
        ],
      );
      await pumpAppItems(
        tester,
        location: '/campaigns/c1',
        inventory: inventory,
        campaignItems: items,
        role: CampaignRole.dm,
      );
      await openGeneralSection(tester, 'content');

      expect(find.byKey(const Key('item-source')), findsOneWidget);
      expect(items.sources.first, ItemSource.all);
      expect(find.text('Daga'), findsOneWidget);
      expect(find.text('Amuleto'), findsOneWidget);
      expect(find.byKey(const Key('homebrew-menu-srd1')), findsNothing);
      expect(find.byKey(const Key('homebrew-menu-hb1')), findsOneWidget);

      expect(find.byKey(const Key('source-chip-homebrew')), findsOneWidget);

      await tapItems(
        tester,
        find.descendant(of: find.byKey(const Key('item-source')), matching: find.text('Campaña')),
      );
      expect(items.sources.last, ItemSource.homebrew);
      expect(find.text('Daga'), findsNothing);
      expect(find.text('Amuleto'), findsOneWidget);
    });
    testWidgets('the DM creates an item with the advanced form', (tester) async {
      final inventory = FakeInventoryRepository();
      final items = FakeCampaignItemsRepository();
      await pumpAppItems(
        tester,
        location: '/campaigns/c1',
        inventory: inventory,
        campaignItems: items,
        role: CampaignRole.dm,
      );
      await openGeneralSection(tester, 'content');
      expect(find.text('No hay objetos que coincidan.'), findsOneWidget);

      await tapItems(tester, find.byKey(const Key('homebrew-new')));
      await tester.enterText(find.byKey(const Key('item-form-name')), 'Espada de la mina');
      await tester.enterText(find.byKey(const Key('item-form-cost')), '25');
      await tapVisibleItems(tester, find.byKey(const Key('homebrew-save')));

      expect(items.created.single['name'], 'Espada de la mina');
      expect(items.created.single['costCp'], 2500);
      expect(find.text('Objeto creado.'), findsOneWidget);
      expect(find.text('Espada de la mina'), findsOneWidget);
    });
    testWidgets('deleting an item in use (409) shows "Está en uso"', (tester) async {
      final inventory = FakeInventoryRepository();
      final items = FakeCampaignItemsRepository(
        homebrew: [const ItemSummary(id: 'hb1', name: 'Amuleto', category: 'MagicItem')],
      )..deleteError = dioError(409);
      await pumpAppItems(
        tester,
        location: '/campaigns/c1',
        inventory: inventory,
        campaignItems: items,
        role: CampaignRole.dm,
      );
      await openGeneralSection(tester, 'content');
      await tapItems(tester, find.byKey(const Key('homebrew-menu-hb1')));
      await tester.tap(find.text('Borrar').last);
      await tester.pumpAndSettle();
      await tapItems(tester, find.byKey(const Key('confirm-action')));

      expect(find.textContaining('Está en uso'), findsOneWidget);
      expect(items.deleted, isEmpty);
    });
    testWidgets('a player sees the list but does not create or edit', (tester) async {
      final inventory = FakeInventoryRepository();
      final items = FakeCampaignItemsRepository(
        homebrew: [const ItemSummary(id: 'hb1', name: 'Amuleto', category: 'MagicItem')],
      );
      await pumpAppItems(
        tester,
        location: '/campaigns/c1',
        inventory: inventory,
        campaignItems: items,
      );
      await openGeneralSection(tester, 'content');
      expect(find.text('Amuleto'), findsOneWidget);
      expect(find.byKey(const Key('homebrew-new')), findsNothing);
      expect(find.byKey(const Key('homebrew-menu-hb1')), findsNothing);
    });
  });
}

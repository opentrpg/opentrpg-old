import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_dnd5e/items/dnd5e_item.dart';

import 'helpers/app_pump.dart';
import 'helpers/item_fakes.dart';
import 'items_fixtures.dart';

void main() {
  group('add item', () {
    testWidgets('the form adds and removes modifier rows and serializes them', (tester) async {
      final inventory = FakeInventoryRepository();
      await pumpAppItems(
        tester,
        location: '/characters/ch1',
        inventory: inventory,
        role: CampaignRole.dm,
      );
      await openInventoryItems(tester);
      await tapItems(tester, find.byKey(const Key('inventory-add')));
      await tapItems(tester, find.byKey(const Key('tab-add-advanced')));
      await tester.enterText(find.byKey(const Key('item-form-name')), 'Guantes ágiles');

      expect(find.byKey(const Key('modifier-kind-0')), findsNothing);
      await tapItems(tester, find.byKey(const Key('modifier-add')));
      await tapItems(tester, find.byKey(const Key('modifier-add')));
      expect(find.byKey(const Key('modifier-kind-1')), findsOneWidget);

      await tapItems(tester, find.byKey(const Key('modifier-target-0')));
      await tester.tap(find.text('Dexterity').last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('modifier-value-0')), '3');
      await tester.pumpAndSettle();
      expect(find.text('+3 Dexterity'), findsOneWidget);

      await tapItems(tester, find.byKey(const Key('modifier-kind-1')));
      await tester.tap(find.text('AC bonus').last);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('modifier-target-1')), findsNothing);
      await tester.enterText(find.byKey(const Key('modifier-value-1')), '1');
      await tester.pumpAndSettle();

      await tapItems(tester, find.byKey(const Key('modifier-add')));
      expect(find.byKey(const Key('modifier-kind-2')), findsOneWidget);
      await tapItems(tester, find.byKey(const Key('modifier-remove-2')));
      expect(find.byKey(const Key('modifier-kind-2')), findsNothing);

      await tapVisibleItems(tester, find.byKey(const Key('composer-submit')));

      final modifiers = inventory.added.single.overrides.modifiers!;
      expect(modifiers, [
        const ItemModifier(kind: 'AbilityBonus', target: 'dex', value: 3),
        const ItemModifier(kind: 'ArmorClassBonus', value: 1),
      ]);
      expect(inventory.added.single.overrides.toJson()['system']['modifiers'], [
        {'kind': 'AbilityBonus', 'target': 'dex', 'value': 3},
        {'kind': 'ArmorClassBonus', 'value': 1},
      ]);
    });
    testWidgets('with a template: unchanged sends no modifiers; removing them sends []', (
      tester,
    ) async {
      Future<FakeInventoryRepository> run({required bool remove}) async {
        final inventory = FakeInventoryRepository();
        await pumpAppItems(
          tester,
          location: '/characters/ch1',
          inventory: inventory,
          role: CampaignRole.dm,
          campaignItems: FakeCampaignItemsRepository(srd: [swordItems, ringItems]),
        );
        await openInventoryItems(tester);
        await tapItems(tester, find.byKey(const Key('inventory-add')));
        await tapItems(tester, find.byKey(const Key('tab-add-advanced')));
        await tapItems(tester, find.byKey(const Key('composer-pick')));
        await tapItems(tester, find.byKey(const Key('item-t-ring')));

        expect(find.byKey(const Key('modifier-kind-1')), findsOneWidget);
        expect(find.text('+2 Dexterity'), findsOneWidget);
        expect(find.text('+10 ft. of speed'), findsOneWidget);
        if (remove) {
          await tapItems(tester, find.byKey(const Key('modifier-remove-1')));
          await tapItems(tester, find.byKey(const Key('modifier-remove-0')));
        }
        await tapVisibleItems(tester, find.byKey(const Key('composer-submit')));
        return inventory;
      }

      final untouched = await run(remove: false);
      expect(untouched.added.single.templateId, 't-ring');
      expect(untouched.added.single.overrides.modifiers, isNull);
      expect(untouched.added.single.overrides.isEmpty, isTrue);

      final removed = await run(remove: true);
      expect(removed.added.single.overrides.modifiers, isEmpty);
      expect(removed.added.single.overrides.toJson(), {
        'system': {'modifiers': <Object>[]},
      });
    });
    testWidgets('the DM creates an item with modifiers in the template form', (tester) async {
      final items = FakeCampaignItemsRepository();
      await pumpAppItems(
        tester,
        location: '/campaigns/c1',
        inventory: FakeInventoryRepository(),
        campaignItems: items,
        role: CampaignRole.dm,
      );
      await openGeneralSection(tester, 'content');
      await tapItems(tester, find.byKey(const Key('homebrew-new')));
      await tester.enterText(find.byKey(const Key('item-form-name')), 'Cinturón de gigante');
      expect(find.byKey(const Key('item-form-attack-bonus')), findsNothing);
      expect(find.byKey(const Key('item-form-damage-bonus')), findsNothing);

      await tapItems(tester, find.byKey(const Key('modifier-add')));
      await tapItems(tester, find.byKey(const Key('modifier-kind-0')));
      await tester.tap(find.text('Set ability').last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('modifier-value-0')), '21');
      await tapVisibleItems(tester, find.byKey(const Key('homebrew-save')));

      expect(items.created.single['system']['modifiers'], [
        const ItemModifier(kind: 'AbilitySet', target: 'str', value: 21).toJson(),
      ]);
    });
  });
}

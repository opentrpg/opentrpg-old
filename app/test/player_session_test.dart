import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/items/dnd5e_item.dart';
import 'package:opentrpg_dnd5e/items/domain/combat_usable.dart';
import 'package:opentrpg_core/core/theme/icon_label.dart';

import 'helpers/app_pump.dart';
import 'helpers/combat_tabs.dart';
import 'helpers/item_fakes.dart';
import 'player_session_fixtures.dart';

void main() {
  group('isCombatUsable', () {
    test('weapons, shields, armor, consumables, charges and attack bonuses', () {
      expect(isCombatUsable(makeEffective()), isTrue);
      expect(isCombatUsable(makeEffective(category: 'Shield', damageDice: null)), isTrue);
      expect(
        isCombatUsable(
          dnd5eEffectiveItem(
            name: 'Chain Mail',
            category: 'Armor',
            armor: const ItemArmor(baseAc: 16),
          ),
        ),
        isTrue,
      );
      expect(isCombatUsable(makeEffective(category: 'Consumable', damageDice: null)), isTrue);
      expect(isCombatUsable(makeEffective(category: 'AdventuringGear', damageDice: null)), isFalse);
      expect(
        isCombatUsable(makeEffective(category: 'MagicItem', damageDice: null), hasCharges: true),
        isTrue,
      );
      expect(
        isCombatUsable(
          makeEffective(
            category: 'MagicItem',
            damageDice: null,
            modifiers: const [ItemModifier(kind: 'AttackBonus', value: 1)],
          ),
        ),
        isTrue,
      );
      expect(isCombatUsableItem(wandItem), isTrue);
      expect(isCombatUsableItem(ropeItem), isFalse);
    });
  });

  group('My session', () {
    testWidgets('combat: combat sheet without rests and filtered items', (tester) async {
      final fakes = await pumpPlayerSession(tester);

      expect(find.byKey(const Key('player-subview')), findsOneWidget);
      expect(find.byKey(const Key('player-combat')), findsOneWidget);
      expect(find.text('Thorin'), findsOneWidget);
      expect(find.byKey(const Key('player-character-name')), findsNothing);
      expect(
        tester.getBottomLeft(find.text('Thorin')).dy,
        lessThanOrEqualTo(tester.getTopLeft(find.byKey(const Key('combat-status'))).dy),
      );
      expect(find.byKey(const Key('hp-bar')), findsOneWidget);
      expect(find.byKey(const Key('rest-short')), findsNothing);

      await openCombatSection(tester, 'more');
      expect(find.byKey(const Key('rest-short')), findsNothing);
      expect(find.byKey(const Key('combat-item-sword')), findsOneWidget);
      expect(find.byKey(const Key('combat-item-potion')), findsOneWidget);
      expect(find.byKey(const Key('combat-item-wand')), findsOneWidget);
      expect(find.byKey(const Key('combat-item-rope')), findsNothing);
      expect(find.byKey(const Key('combat-item-use-sword')), findsNothing);

      await tapAndSettle(tester, find.byKey(const Key('combat-item-use-potion')));
      expect(fakes.inventory.used, ['potion']);
      expect(find.text('Used: Potion of Healing.'), findsOneWidget);
    });

    testWidgets('detail: Session with rests, shops, loot and messages and the six sub-tabs', (
      tester,
    ) async {
      await pumpPlayerSession(tester);
      expect(find.text('Fuera de combate'), findsNothing);
      await openDetailView(tester);

      expect(find.text('Thorin'), findsOneWidget);
      final tabs = tester.widget<TabBar>(find.byKey(const Key('character-detail-tabs')));
      expect(
        [for (final t in tabs.tabs) (t as IconTab).text],
        ['Session', 'Summary', 'Skills', 'Traits', 'Spells', 'Inventory', 'Notes'],
      );
      expect(tabs.controller!.index, 0);
      expect(find.byKey(const Key('player-session')), findsOneWidget);
      expect(find.byKey(const Key('rest-request-short')), findsOneWidget);
      expect(find.byKey(const Key('rest-request-long')), findsOneWidget);
      expect(find.byKey(const Key('rest-short')), findsNothing);
      expect(find.byKey(const Key('player-shops')), findsOneWidget);
      expect(find.byKey(const Key('stash-card')), findsOneWidget);
      expect(find.byKey(const Key('messages-inbox')), findsOneWidget);
      expect(find.byKey(const Key('hp-bar')), findsNothing);
      expect(find.byKey(const Key('player-open-sheet')), findsNothing);
      expect(find.byKey(const Key('player-open-inventory')), findsNothing);

      await openDetailTab(tester, 'tab-inventory');
      expect(find.byKey(const Key('inventory-money')), findsOneWidget);
      expect(find.byKey(const Key('inv-item-rope')), findsOneWidget);

      await tapAndSettle(tester, find.byKey(const Key('player-subview-combat')));
      expect(find.byKey(const Key('player-combat')), findsOneWidget);
      await openDetailView(tester);
      expect(find.byKey(const Key('inventory-money')), findsOneWidget);

      await openDetailTab(tester, 'tab-skills');
      expect(find.text('Athletics'), findsOneWidget);
    });
  });
}

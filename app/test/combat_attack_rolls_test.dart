import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/activity/activity_repository.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/row_icon.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/combat_action_row.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'helpers/combat_tabs.dart';

import 'combat_fixtures.dart';
import 'helpers/icon_expect.dart';

void main() {
  group('attacks and dice', () {
    testWidgets('"Tirar ataque" opens the sheet with the result and the breakdown', (tester) async {
      await pumpCombat(tester, characters: repoCombat(), face: 14);
      await tapCombat(tester, 'attack-roll-0');

      expect(find.byKey(const Key('dice-result')), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const Key('dice-result-total'))).data, '19');
      expect(tester.widget<Text>(find.byKey(const Key('dice-breakdown'))).data, '[14] + 5');
      expect(find.text('Attack: Longsword'), findsOneWidget);
      expect(find.byKey(const Key('dice-critical')), findsNothing);
    });

    testWidgets('the attack row shows its weapon, damage type and dice icons', (tester) async {
      await pumpCombat(tester, characters: repoCombat());
      final row = find.ancestor(
        of: find.byKey(const Key('attack-roll-0')),
        matching: find.byType(CombatActionRow),
      );
      expect(
        tester.widget<RowIcon>(find.descendant(of: row, matching: find.byType(RowIcon))).icon,
        AppIcons.itemWeapon,
      );
      expectIconBefore(
        tester,
        find.byKey(const Key('damage-type-icon-slashing')),
        find.byKey(const Key('attack-damage-text-0')),
        expected: AppIcons.damageSlashing,
      );
      expectIconBefore(
        tester,
        find.descendant(of: find.byKey(const Key('attack-roll-0')), matching: find.byType(AppIcon)),
        find.descendant(of: find.byKey(const Key('attack-roll-0')), matching: find.byType(Text)),
        expected: AppIcons.dice,
      );
    });

    testWidgets('the attack rolled from the Combat tab of the sheet reaches the DM', (
      tester,
    ) async {
      final activity = FakeActivityRepository();
      await pumpCombat(tester, characters: repoCombat(), face: 14, activity: activity);
      await tapCombat(tester, 'attack-roll-0');

      final roll = activity.entries.single;
      expect(
        (roll.kind, roll.title, roll.characterId),
        (ActivityKind.roll, 'Attack: Longsword', 'ch1'),
      );
      expect(roll.detail, startsWith('19 · '));
    });

    testWidgets('a natural 20 highlights the critical hit and doubles the damage dice', (
      tester,
    ) async {
      await pumpCombat(tester, characters: repoCombat(), face: 20);
      await tapCombat(tester, 'attack-roll-0');
      expect(find.byKey(const Key('dice-critical')), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const Key('dice-result-total'))).data, '25');

      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(tester.widget<FilterChip>(find.byKey(const Key('attack-crit-0'))).selected, isTrue);

      await tapCombat(tester, 'attack-damage-0');
      expect(find.text('2d8+3'), findsOneWidget);
      expect(find.text('Damage: Longsword (critical)'), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const Key('dice-result-total'))).data, '19');
    });

    testWidgets('long press chooses advantage or disadvantage', (tester) async {
      await pumpCombat(tester, characters: repoCombat(), face: 14);
      await tester.longPress(find.byKey(const Key('attack-roll-0')));
      await tester.pumpAndSettle();
      await tapCombat(tester, 'mode-advantage');
      expect(find.text('adv+5'), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const Key('dice-breakdown'))).data, '[14 (14)] + 5');
    });

    testWidgets('"Versatile" uses the two-handed damage', (tester) async {
      await pumpCombat(tester, characters: repoCombat(), face: 4);
      await tapCombat(tester, 'attack-versatile-0');
      await tapCombat(tester, 'attack-damage-0');
      expect(find.text('1d10+3'), findsWidgets);
      expect(tester.widget<Text>(find.byKey(const Key('dice-result-total'))).data, '7');
    });

    testWidgets('initiative is rolled with the sheet modifier', (tester) async {
      await pumpCombat(tester, characters: repoCombat(), face: 10);
      await openCombatSection(tester, 'status');
      await tapCombat(tester, 'roll-initiative');
      expect(find.text('Initiative'), findsWidgets);
      expect(tester.widget<Text>(find.byKey(const Key('dice-result-total'))).data, '12');
    });

    testWidgets('the -5/+10 of a feat subtracts from the attack and adds to the damage', (
      tester,
    ) async {
      await pumpCombat(
        tester,
        face: 10,
        characters: repoCombat(
          combat: makeCombatJson(
            attacks: [
              {
                'name': 'Greataxe',
                'attackBonus': 7,
                'damage': '1d12+4',
                'damageType': 'Slashing',
                'properties': ['heavy', 'two-handed'],
                'powerAttack': {
                  'attackPenalty': 5,
                  'damageBonus': 10,
                  'source': 'Maestro de ejemplo',
                },
              },
              {'name': 'Dagger', 'attackBonus': 7, 'damage': '1d4+4', 'damageType': 'Piercing'},
            ],
          ),
        ),
      );
      expect(find.byKey(const Key('attack-power-1')), findsNothing);
      await tapCombat(tester, 'attack-power-0');

      await tapCombat(tester, 'attack-roll-0');
      expect(tester.widget<Text>(find.byKey(const Key('dice-result-total'))).data, '12');
      expect(find.text('Attack: Greataxe (−5/+10)'), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      await tapCombat(tester, 'attack-damage-0');
      expect(find.text('1d12+4+10'), findsWidgets);
      expect(tester.widget<Text>(find.byKey(const Key('dice-result-total'))).data, '24');
    });

    testWidgets('damage without dice ("1+1") is rolled as a fixed amount', (tester) async {
      await pumpCombat(
        tester,
        characters: repoCombat(
          combat: makeCombatJson(
            attacks: [
              {
                'name': 'Unarmed Strike',
                'attackBonus': 3,
                'damage': '1+1',
                'damageType': 'Bludgeoning',
              },
            ],
          ),
        ),
      );
      await tapCombat(tester, 'attack-damage-0');
      expect(tester.widget<Text>(find.byKey(const Key('dice-result-total'))).data, '2');
    });
  });
}

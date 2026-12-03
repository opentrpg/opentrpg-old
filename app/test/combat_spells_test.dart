import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/domain/spell_combat.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';

import 'combat_fixtures.dart';
import 'combat_spell_fixtures.dart';

void main() {
  group('spells in combat', () {
    test('SpellDetail keeps the damage and healing scaling', () {
      expect(fireBoltCombat.damageAtCharacterLevel[5], '2d10');
      expect(fireBoltCombat.damageType, 'Fire');
      expect(fireballCombat.damageAtSlotLevel[9], '14d6');
      expect(cureWoundsCombat.healAtSlotLevel[2], '2d8 + MOD');
      expect(shieldCombat.damageAtSlotLevel, isEmpty);
    });

    test('scaling by casting level and character level', () {
      expect(spellDamageExpression(fireBoltCombat, castLevel: 0, characterLevel: 4), '1d10');
      expect(spellDamageExpression(fireBoltCombat, castLevel: 0, characterLevel: 11), '3d10');
      expect(spellDamageExpression(fireballCombat, castLevel: 5, characterLevel: 5), '10d6');
      expect(
        spellDamageExpression(fireballCombat, castLevel: 3, characterLevel: 5, critical: true),
        '16d6',
      );
      expect(spellHealExpression(cureWoundsCombat, castLevel: 3, modifier: 2), '3d8+2');
      expect(spellHealExpression(cureWoundsCombat, castLevel: 1, modifier: -1), '1d8-1');
      expect(spellHealExpression(cureWoundsCombat, castLevel: 1, modifier: 0), '1d8');
      expect(withModifier('5', 3), '5');
      expect(isCombatSpell(shieldCombat), isFalse);
      expect(
        castLevels(3, const [
          SpellSlot(level: 1, max: 2, used: 0),
          SpellSlot(level: 4, max: 1, used: 0),
        ], null),
        [4],
      );
      expect(castLevels(2, const [], const SpellSlot(level: 3, max: 2, used: 0)), [3]);
      expect(castLevels(2, const [], null), [2]);
    });

    testWidgets('lists cantrips and prepared spells with attack, saving throw or healing', (
      tester,
    ) async {
      await pumpCombat(tester, characters: casterCombat(), catalog: spellCatalogCombat());
      expect(find.byKey(const Key('combat-spells')), findsOneWidget);
      expect(find.byKey(const Key('combat-spell-fire-bolt')), findsOneWidget);
      expect(find.byKey(const Key('combat-spell-fireball')), findsOneWidget);
      expect(find.byKey(const Key('combat-spell-cure-wounds')), findsOneWidget);
      expect(find.byKey(const Key('combat-spell-shield')), findsOneWidget);
      expect(find.byKey(const Key('combat-spell-burning-hands')), findsNothing);

      String facts(String index) => tester
          .widgetList<Text>(
            find.descendant(of: find.byKey(Key('spell-facts-$index')), matching: find.byType(Text)),
          )
          .map((t) => t.data)
          .join(' ');
      expect(facts('fire-bolt'), 'Ranged attack +7 Damage 2d10 fuego');
      expect(facts('fireball'), 'Save DC 15 (Dexterity) Damage 8d6 fuego');
      expect(facts('cure-wounds'), 'Heals 1d8+1');
    });

    testWidgets('a natural 20 on the attack marks a critical hit and doubles the dice', (
      tester,
    ) async {
      await pumpCombat(tester, characters: casterCombat(), catalog: spellCatalogCombat(), face: 20);
      await tapCombat(tester, 'spell-attack-fire-bolt');
      expect(find.text('1d20+7'), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(
        tester.widget<FilterChip>(find.byKey(const Key('spell-crit-fire-bolt'))).selected,
        isTrue,
      );
      await tapCombat(tester, 'spell-damage-fire-bolt');
      expect(find.text('4d10'), findsOneWidget);
      expect(find.text('Damage: Fire Bolt (critical)'), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const Key('dice-result-total'))).data, '40');
    });

    testWidgets(
      'cantrips use their own attack and the critical range drops to 19 if the sheet says so',
      (tester) async {
        final repo = casterCombat(
          wizardExtra: {
            'cantripAttackBonus': 9,
            'criticalRange': 19,
            'criticalRangeSource': 'Chispa (nivel 3)',
          },
        );
        await pumpCombat(tester, characters: repo, catalog: spellCatalogCombat(), face: 19);
        String facts(String index) => tester
            .widgetList<Text>(
              find.descendant(
                of: find.byKey(Key('spell-facts-$index')),
                matching: find.byType(Text),
              ),
            )
            .map((t) => t.data)
            .join(' ');
        expect(facts('fire-bolt'), 'Ranged attack +9 Damage 2d10 fuego');
        await tapCombat(tester, 'spell-attack-fire-bolt');
        expect(find.text('1d20+9'), findsOneWidget);
        expect(find.byKey(const Key('dice-critical')), findsOneWidget);
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();
        expect(
          tester.widget<FilterChip>(find.byKey(const Key('spell-crit-fire-bolt'))).selected,
          isTrue,
        );
      },
    );

    testWidgets('the casting level scales the damage and spends that slot', (tester) async {
      final repo = casterCombat();
      await pumpCombat(tester, characters: repo, catalog: spellCatalogCombat(), face: 1);
      await tapCombat(tester, 'spell-level-fireball');
      await tapCombat(tester, find.text('4').last);
      await tapCombat(tester, 'spell-damage-fireball');
      expect(find.text('9d6'), findsOneWidget);
      expect(find.text('Damage: Fireball (level 4)'), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      await tapCombat(tester, 'spell-spend-fireball');
      expect(repo.slotSpends, [(level: 4, amount: 1)]);
    });
  });
}

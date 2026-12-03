import 'package:flutter/material.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/class_panels.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/panels/critical_damage_roll.dart';

import 'helpers/character_fakes.dart';
import 'helpers/combat_tabs.dart';

import 'combat_fixtures.dart';
import 'combat_panel_fixtures.dart';

void main() {
  group('class panels', () {
    testWidgets('the paladin panel shows the dice of the chosen slot', (tester) async {
      await pumpCombat(
        tester,
        characters: repoCombat(
          classes: paladinClassesCombat,
          combat: makeCombatJson(classPanels: [paladinPanelCombat()]),
        ),
      );
      expect(find.byKey(const Key('class-panel-paladin')), findsOneWidget);
      expect(find.text('Extra dice: 2d8'), findsOneWidget);
      await tapCombat(tester, 'smite-level-2');
      expect(find.text('Extra dice: 3d8'), findsOneWidget);
      expect(find.text('Extra dice: 2d8'), findsNothing);
      await openCombatSection(tester, 'more');
      expect(find.text('Aura of Protection: 10 feet'), findsOneWidget);
    });

    testWidgets('Divine Smite calls the API and shows the result', (tester) async {
      final repo = repoCombat(
        classes: paladinClassesCombat,
        combat: makeCombatJson(classPanels: [paladinPanelCombat()]),
      );
      repo.smiteDice = '3d8';
      await pumpCombat(tester, characters: repo, face: 5);
      await tapCombat(tester, 'smite-level-2');
      await tapCombat(tester, 'smite-confirm');
      expect(repo.smites, [2]);
      expect(find.text('Extra radiant damage: 3d8'), findsOneWidget);

      await tapCombat(tester, 'smite-roll');
      expect(tester.widget<Text>(find.byKey(const Key('dice-result-total'))).data, '15');
      expect(find.text('Divine Smite'), findsWidgets);
    });

    test('Divine Smite: +1d8 against undead up to 6d8 and the critical hit doubles the dice', () {
      expect(smiteDamage('2d8'), '2d8');
      expect(smiteDamage('2d8', againstUndead: true), '3d8');
      expect(smiteDamage('5d8', againstUndead: true), '6d8');
      expect(smiteDamage('6d8', againstUndead: true), '6d8');
      expect(smiteDamage('3d8', critical: true), '6d8');
      expect(smiteDamage('5d8', againstUndead: true, critical: true), '12d8');
      expect(criticalDamage('1d6+3', critical: true), '2d6+3');
      expect(criticalDamage('1d6+3', critical: false), '1d6+3');
    });

    testWidgets('Divine Smite: the Critical and undead boxes change the roll', (tester) async {
      final repo = repoCombat(
        classes: paladinClassesCombat,
        combat: makeCombatJson(classPanels: [paladinPanelCombat()]),
      );
      repo.smiteDice = '3d8';
      await pumpCombat(tester, characters: repo, face: 5);
      await tapCombat(tester, 'smite-level-2');
      await tapCombat(tester, 'smite-confirm');
      await tapCombat(tester, 'smite-undead');
      expect(find.text('Extra radiant damage: 4d8'), findsOneWidget);
      await tapCombat(tester, 'smite-critical');
      expect(find.text('Extra radiant damage: 8d8'), findsOneWidget);

      await tapCombat(tester, 'smite-roll');
      expect(tester.widget<Text>(find.byKey(const Key('dice-result-total'))).data, '40');
      expect(find.text('Divine Smite (critical)'), findsOneWidget);
    });
    testWidgets(
      'a class without its own panel uses the generic one and another can be registered',
      (tester) async {
        final rogue = classPanelSpecs['rogue'];
        classPanelSpecs['rogue'] = ClassPanelSpec(
          actions: (panel, ref) => [Text('Panel de pícaro ${panel.panel.level}')],
        );
        addTearDown(() => classPanelSpecs['rogue'] = rogue!);
        await pumpCombat(
          tester,
          characters: repoCombat(
            classes: const [
              {'classIndex': 'artificer', 'className': 'Artificer', 'level': 3},
            ],
            combat: makeCombatJson(
              classPanels: [
                {'classIndex': 'rogue', 'level': 3, 'data': <String, dynamic>{}},
                {
                  'classIndex': 'artificer',
                  'level': 3,
                  'data': {'infusions': 2},
                },
              ],
            ),
          ),
        );
        expect(find.text('Panel de pícaro 3'), findsOneWidget);
        await openCombatSection(tester, 'more');
        expect(find.text('Artificer (level 3)'), findsOneWidget);
        expect(find.text('infusions: 2'), findsOneWidget);
      },
    );
  });
}

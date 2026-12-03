import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/panel/critical_damage_roll.dart';

import 'class_panel_renderer_fixtures.dart';
import 'combat_fixtures.dart';
import 'combat_server_panels_fixtures.dart';

void main() {
  group('class panels', () {
    testWidgets('Divine Smite offers the slots of the sheet and the dice of each level', (
      tester,
    ) async {
      final repo = panelsRepo(paladinOnlyClasses, [paladinFullJson()], spellSlots: smiteSlots);
      await pumpCombat(tester, characters: repo);
      expect(find.byKey(const Key('class-panel-paladin')), findsOneWidget);
      await tapCombat(tester, 'divine-smite-use');
      expect(find.text('Damage: 2d8'), findsOneWidget);
      await tapCombat(tester, 'divine-smite-level-2');
      expect(find.text('Damage: 3d8'), findsOneWidget);
      expect(find.text('Damage: 2d8'), findsNothing);
    });

    testWidgets('Divine Smite posts the slot level, then rolls the dice', (tester) async {
      final repo = panelsRepo(paladinOnlyClasses, [paladinFullJson()], spellSlots: smiteSlots);
      await pumpCombat(tester, characters: repo, face: 5);
      await tapCombat(tester, 'divine-smite-use');
      await tapCombat(tester, 'divine-smite-level-2');
      await tapCombat(tester, 'divine-smite-confirm');
      expect(repo.runs.single.row, 'divine-smite');
      expect(repo.runs.single.params, {'slotLevel': 2});
      expect(tester.widget<Text>(find.byKey(const Key('dice-result-total'))).data, '15');
      expect(find.text('Divine Smite'), findsWidgets);
    });

    testWidgets('Divine Smite: the Critical and bonus boxes change the roll', (tester) async {
      final repo = panelsRepo(paladinOnlyClasses, [paladinFullJson()], spellSlots: smiteSlots);
      await pumpCombat(tester, characters: repo, face: 5);
      await tapCombat(tester, 'divine-smite-use');
      await tapCombat(tester, 'divine-smite-level-2');
      await tapCombat(tester, 'divine-smite-bonus');
      expect(find.text('Damage: 4d8'), findsOneWidget);
      await tapCombat(tester, 'divine-smite-critical');
      expect(find.text('Damage: 8d8'), findsOneWidget);
      await tapCombat(tester, 'divine-smite-confirm');
      expect(tester.widget<Text>(find.byKey(const Key('dice-result-total'))).data, '40');
      expect(find.text('Divine Smite (critical)'), findsOneWidget);
    });

    testWidgets('a failed run rolls nothing', (tester) async {
      final repo = panelsRepo(paladinOnlyClasses, [paladinFullJson()], spellSlots: smiteSlots);
      await pumpCombat(tester, characters: repo);
      await tapCombat(tester, 'divine-smite-use');
      repo.error = Exception('boom');
      await tapCombat(tester, 'divine-smite-confirm');
      expect(repo.runs, isEmpty);
      expect(find.byKey(const Key('dice-result-total')), findsNothing);
    });

    test('the critical hit doubles only the dice', () {
      expect(criticalDamage('1d6+3', critical: true), '2d6+3');
      expect(criticalDamage('1d6+3', critical: false), '1d6+3');
    });
  });
}

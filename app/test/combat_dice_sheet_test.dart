import 'package:flutter/material.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/app_pump.dart';
import 'helpers/combat_tabs.dart';

import 'combat_fixtures.dart';

void main() {
  group('rolls from the detailed sheet', () {
    testWidgets('saving throws, skills and ability checks carry their modifier', (tester) async {
      await pumpCombat(tester, characters: repoCombat(), startInCombat: false, face: 14);

      await tapCombat(tester, 'save-str');
      expect(find.text('Salvación de Strength'), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const Key('dice-result-total'))).data, '19');
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      await tapCombat(tester, 'ability-dex');
      expect(find.text('Prueba de Dexterity'), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const Key('dice-result-total'))).data, '16');
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      await openDetailTab(tester, 'tab-skills');
      await tapCombat(tester, 'skill-athletics');
      expect(find.text('Atletismo'), findsWidgets);
      expect(tester.widget<Text>(find.byKey(const Key('dice-result-total'))).data, '19');
    });
  });

  group('dice sheet', () {
    testWidgets('the floating button opens the sheet: dice, expression, history and favorites', (
      tester,
    ) async {
      await pumpCombat(tester, characters: repoCombat(), face: 3);
      await tapCombat(tester, 'dice-fab');
      for (final d in ['d4', 'd6', 'd8', 'd10', 'd12', 'd20', 'd100']) {
        expect(find.byKey(Key('die-$d')), findsOneWidget);
      }
      expect(find.text('You have not rolled any dice yet.'), findsOneWidget);

      await tapCombat(tester, 'die-d6');
      await tapCombat(tester, 'die-d6');
      await tapCombat(tester, 'die-d4');
      expect(
        tester.widget<TextField>(find.byKey(const Key('dice-expression'))).controller?.text,
        '2d6+1d4',
      );
      await tester.enterText(find.byKey(const Key('dice-expression')), '2d6+3');
      await tapCombat(tester, 'dice-roll');
      expect(tester.widget<Text>(find.byKey(const Key('dice-result-total'))).data, '9');
      expect(find.byKey(const Key('history-0')), findsOneWidget);

      await tapCombat(tester, 'dice-favorite-add');
      expect(find.byKey(const Key('favorite-2d6+3')), findsOneWidget);

      await tester.enterText(find.byKey(const Key('dice-expression')), '2d');
      await tapCombat(tester, 'dice-roll');
      expect(find.textContaining('is not a valid part'), findsOneWidget);

      await tapCombat(tester, 'dice-clear-history');
      expect(find.text('You have not rolled any dice yet.'), findsOneWidget);
    });

    testWidgets('the sheet advantage turns the 1d20 into adv', (tester) async {
      await pumpCombat(tester, characters: repoCombat(), face: 3);
      await tapCombat(tester, 'dice-fab');
      await tester.enterText(find.byKey(const Key('dice-expression')), '1d20+2');
      await tapCombat(tester, find.text('Advantage'));
      await tapCombat(tester, 'dice-roll');
      expect(find.text('adv+2'), findsWidgets);
    });
  });

  group('permissions', () {
    testWidgets('whoever is neither owner nor DM cannot write but can roll dice', (tester) async {
      final repo = repoCombat(ownerUserId: 'p2');
      await pumpCombat(tester, characters: repo, role: CampaignRole.player);
      expect(tester.widget<ButtonStyleButton>(find.byKey(const Key('hp-minus'))).onPressed, isNull);
      await openCombatSection(tester, 'more');
      expect(
        tester.widget<ButtonStyleButton>(find.byKey(const Key('rest-request-long'))).onPressed,
        isNull,
      );
      await openCombatSection(tester, 'spells');
      await tapCombat(tester, 'combat-slot-1-pips');
      expect(repo.slotSpends, isEmpty);
      await openCombatSection(tester, 'actions');
      await tapCombat(tester, 'attack-roll-0');
      expect(find.byKey(const Key('dice-result')), findsOneWidget);
    });

    testWidgets('the DM can write on another character', (tester) async {
      final repo = repoCombat(ownerUserId: 'p2', temp: 0);
      await pumpCombat(tester, characters: repo, role: CampaignRole.dm);
      await tapCombat(tester, 'hp-minus');
      expect(repo.damageCalls, hasLength(1));
    });
  });

  group('Combat tab', () {
    testWidgets('Combat is the first tab and the last chosen one is remembered per character', (
      tester,
    ) async {
      final repo = repoCombat();
      SharedPreferences.setMockInitialValues({'character.otro.tab': 'combat'});
      final prefs = await SharedPreferences.getInstance();
      await pumpCombat(tester, characters: repo, prefs: prefs);
      final tabs = tester.widget<TabBar>(find.byKey(const Key('character-tabs')));
      expect((tabs.tabs.first as Tab).text, 'Combat');
      expect(tabs.tabs, hasLength(2));
      expect(find.byKey(const Key('combat-view')), findsNothing);
      expect(find.byKey(const Key('view-mode')), findsNothing);

      await tapCombat(tester, 'tab-combat');
      expect(find.byKey(const Key('combat-view')), findsOneWidget);
      expect(find.byKey(const Key('character-title')), findsOneWidget);
      expect(find.byKey(const Key('character-status')), findsNothing);
      expect(find.byKey(const Key('tab-detail')), findsOneWidget);
      expect(prefs.getString('character.ch1.mainView'), 'combat');

      await tester.pumpWidget(const SizedBox());
      await pumpCombat(tester, characters: repo, prefs: prefs);
      expect(find.byKey(const Key('combat-view')), findsOneWidget);

      await openDetailTab(tester, 'tab-spells');
      expect(find.byKey(const Key('combat-view')), findsNothing);
      expect(prefs.getString('character.ch1.tab'), 'spells');
      expect(prefs.getString('character.ch1.mainView'), 'detail');
    });

    testWidgets('a character left in the old Combat mode opens on that tab', (tester) async {
      SharedPreferences.setMockInitialValues({'character.ch1.view': 'combat'});
      final prefs = await SharedPreferences.getInstance();
      await pumpCombat(tester, characters: repoCombat(), prefs: prefs);
      expect(find.byKey(const Key('combat-view')), findsOneWidget);
    });
  });
}

import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/core/theme/use_markers.dart';

import 'helpers/character_fakes.dart';
import 'helpers/combat_tabs.dart';

import 'combat_fixtures.dart';

void main() {
  group('spell slots', () {
    testWidgets('tapping a level spends a slot and long press restores it', (tester) async {
      final repo = repoCombat();
      await pumpCombat(tester, characters: repo);
      await openCombatSection(tester, 'spells');
      Finder pips({required bool filled}) => find.descendant(
        of: find.byKey(const Key('combat-slot-1')),
        matching: find.byWidgetPredicate(
          (w) =>
              w is CustomPaint &&
              w.painter is UseMarkerPainter &&
              (w.painter! as UseMarkerPainter).spent != filled,
        ),
      );
      expect(pips(filled: true), findsNWidgets(2));

      await tapCombat(tester, 'combat-slot-1-pips');
      expect(repo.slotSpends, [(level: 1, amount: 1)]);
      expect(pips(filled: true), findsNWidgets(1));
      expect(pips(filled: false), findsNWidgets(1));

      await tester.longPress(find.byKey(const Key('combat-slot-1-pips')));
      await tester.pumpAndSettle();
      expect(repo.slotRestores, [(level: 1, amount: 1)]);
      expect(pips(filled: true), findsNWidgets(2));
    });

    testWidgets('without available slots it warns and does not call the server', (tester) async {
      final repo = repoCombat(
        combat: makeCombatJson(
          spellSlots: [
            {'level': 2, 'max': 1, 'used': 1},
          ],
        ),
      );
      await pumpCombat(tester, characters: repo);
      await openCombatSection(tester, 'spells');
      await tapCombat(tester, 'combat-slot-2-pips');
      expect(repo.slotSpends, isEmpty);
      expect(find.text('No level 2 slots left.'), findsOneWidget);
    });

    testWidgets('pact magic goes apart and spends level 0', (tester) async {
      final repo = repoCombat(
        combat: makeCombatJson(spellSlots: const [], pactSlots: {'level': 3, 'max': 2, 'used': 0}),
      );
      await pumpCombat(tester, characters: repo);
      await openCombatSection(tester, 'spells');
      expect(find.text('Pact (lvl. 3)'), findsOneWidget);
      await tapCombat(tester, 'combat-pact-slots-pips');
      expect(repo.slotSpends, [(level: 0, amount: 1)]);
    });
  });

  group('rests', () {
    testWidgets('the DM rests directly; the player asks the DM for the rest', (tester) async {
      await pumpCombat(tester, characters: repoCombat(), role: CampaignRole.dm);
      await openCombatSection(tester, 'more');
      expect(find.byKey(const Key('rest-short')), findsOneWidget);
      expect(find.byKey(const Key('rest-request-short')), findsNothing);
    });

    testWidgets('the player has no direct rest buttons', (tester) async {
      await pumpCombat(tester, characters: repoCombat(), role: CampaignRole.player);
      await openCombatSection(tester, 'more');
      expect(find.byKey(const Key('rest-short')), findsNothing);
      expect(find.byKey(const Key('rest-long')), findsNothing);
      expect(find.byKey(const Key('rest-request-short')), findsOneWidget);
      expect(find.byKey(const Key('rest-request-long')), findsOneWidget);
    });

    testWidgets('the short rest asks for Hit Dice per class', (tester) async {
      final repo = repoCombat();
      await pumpCombat(tester, characters: repo, role: CampaignRole.dm);
      await openCombatSection(tester, 'more');
      await tapCombat(tester, 'rest-short');
      expect(find.text('Fighter (d10)\n3 of 3 left'), findsOneWidget);
      await tapCombat(tester, 'hit-dice-fighter-plus');
      await tapCombat(tester, 'hit-dice-fighter-plus');
      await tapCombat(tester, 'rest-short-confirm');
      expect(repo.shortRests, [
        {'fighter': 2},
      ]);
      expect(find.text('Short rest completed.'), findsOneWidget);
    });

    testWidgets('the long rest asks for confirmation', (tester) async {
      final repo = repoCombat();
      await pumpCombat(tester, characters: repo, role: CampaignRole.dm);
      await openCombatSection(tester, 'more');
      await tapCombat(tester, 'rest-long');
      expect(repo.longRests, 0);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(repo.longRests, 0);

      await tapCombat(tester, 'rest-long');
      await tapCombat(tester, 'confirm-action');
      expect(repo.longRests, 1);
    });
  });
}

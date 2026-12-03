import 'package:flutter/material.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';

import 'helpers/character_fakes.dart';

import 'combat_fixtures.dart';
import 'combat_panel_fixtures.dart';

void main() {
  group('class panels', () {
    testWidgets('Lay on Hands: "Heal myself" uses the slider', (tester) async {
      final repo = repoCombat(
        classes: paladinClassesCombat,
        combat: makeCombatJson(classPanels: [paladinPanelCombat(loh: 25, lohUsed: 5)]),
      );
      await pumpCombat(tester, characters: repo);
      expect(find.text('20 / 25'), findsWidgets);
      expect(find.byKey(const Key('loh-self')), findsNothing);
      expect(find.byKey(const Key('loh-apply')), findsNothing);

      final slider = find.byKey(const Key('loh-slider'));
      await tester.drag(slider, const Offset(100, 0));
      await tester.pumpAndSettle();
      final amount = int.parse(tester.widget<Text>(find.byKey(const Key('loh-amount'))).data!);
      expect(amount, greaterThan(1));

      expect(find.text('Heal myself'), findsOneWidget);
      expect(find.text('Heal another'), findsOneWidget);
      await tapCombat(tester, 'loh-heal-self');
      expect(repo.classActions.last.action, 'lay-on-hands');
      expect(repo.classActions.last.body, {'amount': amount, 'targetSelf': true});
    });

    testWidgets('Lay on Hands: "Heal another" picks a character of the campaign', (tester) async {
      final repo = FakeCharactersRepository(
        characters: [
          makeCharacterJson(
            status: 'Active',
            classes: paladinClassesCombat,
            combat: makeCombatJson(classPanels: [paladinPanelCombat(loh: 25)]),
          ),
          makeCharacterJson(id: 'ch2', name: 'Elara', status: 'Active', ownerUserId: 'u2'),
        ],
      );
      await pumpCombat(tester, characters: repo);

      await tapCombat(tester, 'loh-heal-other');
      expect(find.byKey(const Key('loh-other-sheet')), findsOneWidget);
      expect(find.byKey(const Key('loh-target-ch2')), findsOneWidget);
      expect(find.byKey(const Key('loh-target-ch1')), findsNothing);
      expect(find.byKey(const Key('loh-target-free')), findsOneWidget);

      await tapCombat(tester, 'loh-target-ch2');
      expect(find.byKey(const Key('loh-other-sheet')), findsNothing);
      expect(repo.classActions.last.action, 'lay-on-hands');
      expect(repo.classActions.last.body, {
        'amount': 1,
        'targetSelf': false,
        'note': 'Curar a Elara',
      });
      expect(find.text('You healed Elara for 1 HP.'), findsOneWidget);
    });

    testWidgets('Lay on Hands: "Another creature" accepts a free name', (tester) async {
      final repo = repoCombat(
        classes: paladinClassesCombat,
        combat: makeCombatJson(classPanels: [paladinPanelCombat(loh: 25)]),
      );
      await pumpCombat(tester, characters: repo);

      await tapCombat(tester, 'loh-heal-other');
      final confirm = find.byKey(const Key('loh-target-free-confirm'));
      expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
      await tester.enterText(find.byKey(const Key('loh-target-free')), 'Caballo de guerra');
      await tester.pumpAndSettle();
      await tapCombat(tester, confirm);

      expect(repo.classActions.last.body['targetSelf'], isFalse);
      expect(repo.classActions.last.body['note'], 'Curar a Caballo de guerra');
      expect(find.text('You healed Caballo de guerra for 1 HP.'), findsOneWidget);
    });

    testWidgets('Lay on Hands: without a pool both buttons are disabled', (tester) async {
      final repo = repoCombat(
        classes: paladinClassesCombat,
        combat: makeCombatJson(classPanels: [paladinPanelCombat(loh: 5, lohUsed: 5)]),
      );
      await pumpCombat(tester, characters: repo);
      for (final key in ['loh-heal-self', 'loh-heal-other']) {
        expect(tester.widget<ButtonStyleButton>(find.byKey(Key(key))).onPressed, isNull);
      }
    });

    testWidgets('Channel Divinity spends the resource', (tester) async {
      final repo = repoCombat(
        classes: paladinClassesCombat,
        combat: makeCombatJson(
          resources: [
            {
              'id': 'cd1',
              'key': 'channel-divinity',
              'name': 'Channel Divinity',
              'max': 1,
              'used': 0,
              'recharge': 'ShortRest',
            },
          ],
          classPanels: [paladinPanelCombat()],
        ),
      );
      await pumpCombat(tester, characters: repo);
      await tapCombat(tester, 'channel-divinity');
      expect(repo.resourceSpends, [(id: 'cd1', amount: 1)]);
    });
  });
}

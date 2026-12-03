import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/ui/level_up/hit_points_step.dart';

import 'level_up_plans_fixtures.dart';
import 'level_up_fixtures.dart';

void main() {
  group('Level-up wizard', () {
    testWidgets('auxiliary levels are listed apart with their requirements', (tester) async {
      final plan = levelUpPlanJson();
      (plan['classes'] as List).add({
        'classIndex': 'ejemplo-velo',
        'name': 'Velo de ejemplo',
        'allowed': true,
        'reason': null,
        'hitDie': 6,
        'isNew': true,
        'currentLevel': 0,
        'subclassIndex': null,
        'auxiliary': true,
        'prerequisitesText': 'Haber jurado ante un santuario de ejemplo.',
      });
      final (:characters, router: _) = await pumpLevelUp(tester, plan: plan);

      expect(find.byKey(const Key('levelup-auxiliary')), findsOneWidget);
      expect(find.text('Auxiliary level · d6'), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('levelup-class-prerequisites-ejemplo-velo'))).data,
        'Requirements: Haber jurado ante un santuario de ejemplo.',
      );
      expect(
        tester.getTopLeft(find.byKey(const Key('levelup-class-ejemplo-velo'))).dy,
        greaterThan(tester.getTopLeft(find.byKey(const Key('levelup-class-wizard'))).dy),
      );
      await levelUpTapKey(tester, 'levelup-class-ejemplo-velo');
      expect(characters.levelUpPlanRequests, [null, 'ejemplo-velo']);
    });

    testWidgets('loads the plan with the class preselected and the automatic features', (
      tester,
    ) async {
      final (:characters, router: _) = await pumpLevelUp(tester, plan: archetypeLevelUpPlan());

      expect(find.byKey(const Key('levelup-class')), findsOneWidget);
      expect(find.text('YOU LEVEL UP TO LEVEL 3'), findsOneWidget);
      expect(characters.levelUpPlanRequests, [null]);
      expect(find.byKey(const Key('levelup-class-fighter')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('levelup-class-fighter')),
          matching: find.text('Fighter'),
        ),
        findsOneWidget,
        reason: 'an English device reads the English class name',
      );
      expect(
        find.byKey(const Key('levelup-class-reason-wizard')),
        findsOneWidget,
        reason: 'the disallowed class shows the reason',
      );
      expect(find.text('Necesitas Inteligencia 13 (tienes 11).'), findsOneWidget);
      expect(find.byKey(const Key('levelup-feature-martial-archetype')), findsOneWidget);
      expect(find.byKey(const Key('levelup-feature-keen-edge')), findsNothing);

      await levelUpTapKey(tester, 'levelup-class-wizard');
      expect(characters.levelUpPlanRequests, [null]);

      await levelUpTap(tester, find.text('Martial Archetype').first);
      expect(find.text('Martial Archetype description.'), findsOneWidget);
    });

    testWidgets('HP out of range blocks advancing', (tester) async {
      await pumpLevelUp(tester, plan: archetypeLevelUpPlan());
      await levelUpNext(tester);
      expect(find.byKey(const Key('levelup-hp')), findsOneWidget);
      expect(find.text('Roll 1d10 and write the result'), findsOneWidget);

      await levelUpNext(tester);
      expect(levelUpError('Enter the die result (1-10)'), findsOneWidget);

      await levelUpWriteHp(tester, '11');
      await levelUpNext(tester);
      expect(levelUpError('Enter the die result (1-10)'), findsOneWidget);
      expect(find.byKey(const Key('levelup-hp')), findsOneWidget);

      await levelUpWriteHp(tester, '0');
      await levelUpNext(tester);
      expect(find.byKey(const Key('levelup-hp')), findsOneWidget);

      await levelUpWriteHp(tester, '7');
      expect(find.text('+ Con 2 = +9 HP'), findsOneWidget);
      await levelUpNext(tester);
      expect(find.byKey(const Key('levelup-choice-subclass')), findsOneWidget);
    });

    test('the fixed HP value is half the die plus one', () {
      expect([6, 8, 10, 12].map(fixedHitPoints), [4, 5, 6, 7]);
    });

    testWidgets('HP: "Roll" uses the virtual dice and "Use the fixed value" fills the field', (
      tester,
    ) async {
      await pumpLevelUp(tester, plan: archetypeLevelUpPlan(), face: 9);
      await levelUpNext(tester);
      await levelUpTapKey(tester, 'levelup-hp-roll');
      expect(find.text('9'), findsWidgets);
      expect(find.text('+ Con 2 = +11 HP'), findsOneWidget);

      await levelUpTapKey(tester, 'levelup-hp-fixed');
      expect(find.text('Use the fixed value (6)'), findsOneWidget);
      expect(find.text('+ Con 2 = +8 HP'), findsOneWidget);
      expect(find.byKey(const Key('levelup-hp-fixed-hint')), findsOneWidget);
      await levelUpNext(tester);
      expect(find.byKey(const Key('levelup-choice-subclass')), findsOneWidget);
    });

    testWidgets('at 400 dp each dot of the indicator is tapped at 48 × 48 dp', (tester) async {
      await pumpLevelUp(tester, plan: archetypeLevelUpPlan(), size: const Size(400, 860));
      await levelUpNext(tester);
      final cells = find.byWidgetPredicate((w) {
        final key = w.key;
        return key is ValueKey<String> && key.value.startsWith('levelup-dot-');
      });
      expect(cells, findsWidgets);
      for (final element in cells.evaluate()) {
        final size = tester.getSize(find.byWidget(element.widget));
        expect(size.width, greaterThanOrEqualTo(48), reason: '${element.widget.key}');
        expect(size.height, greaterThanOrEqualTo(48), reason: '${element.widget.key}');
      }
      final first = cells.first;
      await tester.tapAt(tester.getTopLeft(first) + const Offset(3, 3));
      await tester.pumpAndSettle();
      expect(find.textContaining('Step 1 of'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}

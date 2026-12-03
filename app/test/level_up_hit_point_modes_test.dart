import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/hit_point_mode_fakes.dart';
import 'level_up_fixtures.dart';
import 'level_up_plans_fixtures.dart';

void main() {
  group('level-up hit point modes', () {
    Future<void> toReview(WidgetTester tester) async {
      await levelUpNext(tester);
      await levelUpTapKey(tester, 'levelup-option-subclass-champion');
      await levelUpNext(tester);
    }

    testWidgets('only the fixed mode: the step is neither shown nor counted, the value is sent', (
      tester,
    ) async {
      final (:characters, router: _) = await pumpLevelUp(
        tester,
        plan: archetypeLevelUpPlan(),
        rules: inventedHitPointRules(roll: false),
      );
      expect(find.byKey(const Key('levelup-dot-hp')), findsNothing);
      expect(find.text('1 / 3'), findsOneWidget);
      await levelUpNext(tester);
      expect(find.byKey(const Key('levelup-hp-mode')), findsNothing);
      expect(find.byKey(const Key('levelup-hp-field')), findsNothing);
      await levelUpTapKey(tester, 'levelup-option-subclass-champion');
      await levelUpNext(tester);
      expect(find.byKey(const Key('levelup-review-hp')), findsOneWidget);
      expect(find.byKey(const Key('levelup-edit-hp')), findsNothing);
      await levelUpTapKey(tester, 'levelup-confirm');
      expect(characters.levelUpBodies.single['hitPointsRolled'], 6);
      expect(characters.patches, isEmpty);
    });

    testWidgets('only rolling: the field and dice, without the fixed button', (tester) async {
      await pumpLevelUp(
        tester,
        plan: archetypeLevelUpPlan(),
        rules: inventedHitPointRules(fixed: false),
      );
      await levelUpNext(tester);
      expect(find.byKey(const Key('levelup-hp-mode')), findsNothing);
      expect(find.byKey(const Key('levelup-hp-field')), findsOneWidget);
      expect(find.byKey(const Key('levelup-hp-roll')), findsOneWidget);
      expect(find.byKey(const Key('levelup-hp-fixed')), findsNothing);
    });

    testWidgets('choosing another mode sets it on the sheet before leveling up', (tester) async {
      final (:characters, router: _) = await pumpLevelUp(
        tester,
        plan: archetypeLevelUpPlan(),
        rules: inventedHitPointRules(),
        isDm: true,
      );
      await levelUpNext(tester);
      expect(find.text('Invented steady way'), findsOneWidget);
      expect(find.text('Invented dice way'), findsOneWidget);
      await levelUpTapKey(tester, 'levelup-hp-mode-roll');
      await levelUpWriteHp(tester, '7');
      await toReview(tester);
      await levelUpTapKey(tester, 'levelup-confirm');

      final patch = characters.patches.single.toJson();
      expect(patch['hpMode'], 'Roll');
      expect((patch['overrides'] as List).single['field'], 'hitPointsMax');
      expect(characters.levelUpBodies.single['hitPointsRolled'], 7);
    });

    testWidgets('a mode change waiting for the DM stops the level up', (tester) async {
      final (:characters, router: _) = await pumpLevelUp(
        tester,
        plan: archetypeLevelUpPlan(),
        rules: inventedHitPointRules(),
      );
      await levelUpNext(tester);
      await levelUpTapKey(tester, 'levelup-hp-mode-roll');
      await levelUpWriteHp(tester, '7');
      await toReview(tester);
      await levelUpTapKey(tester, 'levelup-confirm');

      expect(characters.patches, hasLength(1));
      expect(characters.levelUpBodies, isEmpty);
      expect(find.text('The DM must approve the hit point mode change first.'), findsWidgets);
    });
  });
}

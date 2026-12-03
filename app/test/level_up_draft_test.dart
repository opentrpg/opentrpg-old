import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/app_pump.dart';
import 'level_up_fixtures.dart';
import 'level_up_plans_fixtures.dart';

void main() {
  group('pausable level-up wizard', () {
    testWidgets('closing keeps the progress, To do shows the step and reopening restores it', (
      tester,
    ) async {
      final (characters: _, :router) = await pumpLevelUp(
        tester,
        plan: archetypeLevelUpPlan(),
        location: '/campaigns/c1/player',
      );
      expect(find.text('Thorin · step 1 of 4'), findsNothing);
      await levelUpTapKey(tester, 'todo-open-level-up:ch1:3');
      expect(find.byKey(const Key('wizard-close')), findsOneWidget);
      expect(find.text('1 / 4'), findsOneWidget);

      await levelUpNext(tester);
      await levelUpWriteHp(tester, '7');
      await levelUpNext(tester);
      expect(find.text('3 / 4'), findsOneWidget);

      await levelUpTapKey(tester, 'wizard-close');
      expect(locationOf(router), '/campaigns/c1/player');
      expect(find.text('Thorin · step 3 of 4'), findsOneWidget);

      await levelUpTapKey(tester, 'todo-open-level-up:ch1:3');
      expect(find.text('3 / 4'), findsOneWidget);
      await levelUpTapKey(tester, 'levelup-back');
      expect(find.text('2 / 4'), findsOneWidget);
      expect(find.widgetWithText(TextField, '7'), findsOneWidget);
    });

    testWidgets('the system back button also leaves the wizard', (tester) async {
      final (characters: _, :router) = await pumpLevelUp(
        tester,
        plan: archetypeLevelUpPlan(),
        location: '/campaigns/c1/player',
      );
      await levelUpTapKey(tester, 'todo-open-level-up:ch1:3');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(locationOf(router), '/campaigns/c1/player');
    });
  });
}

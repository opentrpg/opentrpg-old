import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'level_up_plans_fixtures.dart';
import 'level_up_fixtures.dart';

void main() {
  group('Level-up wizard', () {
    testWidgets('sends the expected body, celebrates and goes back to My session', (tester) async {
      final (:characters, :router) = await pumpLevelUp(
        tester,
        plan: archetypeLevelUpPlan(),
        location: '/campaigns/c1/player',
      );
      expect(locationOf(router), '/campaigns/c1/player');
      await levelUpTapKey(tester, 'todo-open-level-up:ch1:3');
      expect(locationOf(router), '/characters/ch1/level-up');

      await levelUpNext(tester);
      await levelUpWriteHp(tester, '7');
      await levelUpNext(tester);
      await levelUpTapKey(tester, 'levelup-option-subclass-tactician');
      expect(find.byKey(const Key('levelup-dot-choice-maneuvers')), findsOneWidget);
      await levelUpTapKey(tester, 'levelup-option-subclass-champion');
      await levelUpNext(tester);
      expect(find.byKey(const Key('levelup-review')), findsOneWidget);

      await levelUpTapKey(tester, 'levelup-confirm');
      expect(characters.levelUpBodies.single, {
        'classIndex': 'fighter',
        'hitPointsRolled': 7,
        'choices': [
          {
            'key': 'subclass',
            'selected': ['champion'],
          },
        ],
      });
      expect(find.byKey(const Key('level-up-celebration')), findsOneWidget);
      expect(find.byKey(const Key('level-up-number')), findsOneWidget);

      await levelUpTapKey(tester, 'level-up-dismiss');
      expect(find.byKey(const Key('level-up-celebration')), findsNothing);
      expect(locationOf(router), '/campaigns/c1/player');
      expect(find.byKey(const Key('todo-level-up:ch1:3')), findsNothing);
      expect(find.byKey(const Key('todo-tray')), findsNothing);
    });

    testWidgets('a 409 shows the server message and stays on the summary', (tester) async {
      final (:characters, router: _) = await pumpLevelUp(tester, plan: archetypeLevelUpPlan());
      characters.levelUpError = levelUpProblem(409, 'El DM no te ha concedido ningún nivel.');
      await levelUpNext(tester);
      await levelUpWriteHp(tester, '4');
      await levelUpNext(tester);
      await levelUpTapKey(tester, 'levelup-option-subclass-champion');
      await levelUpNext(tester);

      await levelUpTapKey(tester, 'levelup-confirm');
      expect(characters.levelUpBodies, hasLength(1));
      expect(find.byKey(const Key('level-up-celebration')), findsNothing);
      expect(find.byKey(const Key('levelup-review')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('levelup-submit-error')),
          matching: find.text('El DM no te ha concedido ningún nivel.'),
          matchRoot: true,
        ),
        findsOneWidget,
      );
    });

    testWidgets('without a granted level the plan shows the error', (tester) async {
      final characters = FakeCharactersRepository(characters: [levelUpCharacterJson()]);
      characters.levelUpPlanError = levelUpProblem(409, 'No tienes ningún nivel pendiente.');
      await pumpRealApp(
        tester,
        location: '/characters/ch1/level-up',
        fakes: AppFakes(characters: characters),
      );
      expect(find.byKey(const Key('levelup-load-error')), findsOneWidget);
      expect(find.text('No tienes ningún nivel pendiente.'), findsOneWidget);
    });
  });
}

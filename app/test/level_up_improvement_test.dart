import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/arrow_text.dart';
import 'level_up_plans_fixtures.dart';
import 'level_up_fixtures.dart';

void main() {
  group('Level-up wizard', () {
    testWidgets('the choices of an option are asked only when it is picked', (tester) async {
      final plan = levelUpPlanJson(
        choices: [
          levelUpChoiceJson(
            'senal',
            'Señal',
            'OptionSet',
            options: [
              levelUpOptionJson('ejemplo-senal-coro', 'Señal de coro'),
              levelUpOptionJson('ejemplo-senal-faro', 'Señal de faro'),
            ],
          ),
          levelUpChoiceJson(
            'ejemplo-senal-coro/arma',
            'Arma de ejemplo',
            'Weapon',
            options: [levelUpOptionJson('ejemplo-guadana', 'Guadaña de ejemplo')],
          )..['requires'] = {'choiceKey': 'senal', 'index': 'ejemplo-senal-coro'},
        ],
      );
      final (:characters, router: _) = await pumpLevelUp(tester, plan: plan);
      await levelUpNext(tester);
      await levelUpWriteHp(tester, '6');
      await levelUpNext(tester);

      await levelUpTapKey(tester, 'levelup-option-senal-ejemplo-senal-faro');
      await levelUpNext(tester);
      expect(find.byKey(const Key('levelup-review')), findsOneWidget);

      await levelUpTapKey(tester, 'levelup-back');
      await levelUpTapKey(tester, 'levelup-option-senal-ejemplo-senal-faro');
      await levelUpTapKey(tester, 'levelup-option-senal-ejemplo-senal-coro');
      await levelUpNext(tester);
      expect(find.byKey(const Key('levelup-choice-ejemplo-senal-coro/arma')), findsOneWidget);
      await levelUpNext(tester);
      expect(find.byKey(const Key('levelup-review')), findsNothing);
      await levelUpTapKey(tester, 'levelup-option-ejemplo-senal-coro/arma-ejemplo-guadana');
      await levelUpNext(tester);
      await levelUpTapKey(tester, 'levelup-confirm');
      expect(characters.levelUpBodies.single['choices'], [
        {
          'key': 'senal',
          'selected': ['ejemplo-senal-coro'],
        },
        {
          'key': 'ejemplo-senal-coro/arma',
          'selected': ['ejemplo-guadana'],
        },
      ]);
    });

    testWidgets('Improvement: spreads 2 points with the cap of 20 live', (tester) async {
      await pumpLevelUp(
        tester,
        plan: improvementLevelUpPlan(),
        character: levelUpCharacterJson(pendingLevelUpTo: 4),
      );
      await levelUpNext(tester);
      await levelUpWriteHp(tester, '5');
      await levelUpNext(tester);
      expect(find.byKey(const Key('levelup-choice-asi')), findsOneWidget);
      expect(find.text('Points spent: 0 of 2'), findsOneWidget);

      await levelUpTapKey(tester, 'levelup-asi-str-plus');
      expect(findArrowText('19 → 20'), findsOneWidget);
      expect(find.byKey(const Key('levelup-asi-cap-str')), findsOneWidget);
      await levelUpTapKey(tester, 'levelup-asi-str-plus');
      expect(find.text('Points spent: 1 of 2'), findsOneWidget);

      await levelUpNext(tester);
      expect(levelUpError('Spread 2 points (none can go above 20)'), findsOneWidget);

      await levelUpTapKey(tester, 'levelup-asi-dex-plus');
      expect(find.text('Points spent: 2 of 2'), findsOneWidget);
      expect(findArrowText('15 → 16'), findsOneWidget);
      await levelUpTapKey(tester, 'levelup-asi-con-plus');
      expect(find.text('Points spent: 2 of 2'), findsOneWidget);

      await levelUpNext(tester);
      expect(find.byKey(const Key('levelup-review')), findsOneWidget);
      expect(find.text('+1 Str, +1 Dex'), findsOneWidget);
    });

    testWidgets('Improvement: a maximum of the sheet itself allows going over 20', (tester) async {
      await pumpLevelUp(
        tester,
        plan: improvementLevelUpPlan(),
        character: levelUpCharacterJson(
          pendingLevelUpTo: 4,
          sheetExtra: {
            'abilityMaxScores': {'str': 22},
          },
        ),
      );
      await levelUpNext(tester);
      await levelUpWriteHp(tester, '5');
      await levelUpNext(tester);

      await levelUpTapKey(tester, 'levelup-asi-str-plus');
      expect(findArrowText('19 → 20'), findsOneWidget);
      expect(find.byKey(const Key('levelup-asi-cap-str')), findsNothing);
      await levelUpTapKey(tester, 'levelup-asi-str-plus');
      expect(findArrowText('19 → 21'), findsOneWidget);
      expect(find.text('Points spent: 2 of 2'), findsOneWidget);

      await levelUpNext(tester);
      expect(find.byKey(const Key('levelup-review')), findsOneWidget);
      expect(find.text('+2 Str'), findsOneWidget);
    });
  });
}

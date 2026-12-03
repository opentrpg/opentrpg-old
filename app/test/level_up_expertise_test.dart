import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'level_up_plans_fixtures.dart';
import 'level_up_fixtures.dart';

void main() {
  group('Phase 25: option cost and same-level expertise', () {
    testWidgets('expertise offers the skill just chosen at the same level', (tester) async {
      final (:characters, router: _) = await pumpLevelUp(
        tester,
        plan: levelUpPlanJson(
          choices: [
            levelUpChoiceJson(
              'habilidad',
              'Habilidad',
              'Skill',
              options: [
                levelUpOptionJson('arcana', 'Arcana'),
                levelUpOptionJson('history', 'History'),
              ],
            ),
            levelUpChoiceJson(
              'pericia',
              'Pericia',
              'Expertise',
              options: [
                levelUpOptionJson('athletics', 'Athletics'),
                levelUpOptionJson(
                  'arcana',
                  'Arcana',
                  requires: {'choiceKey': 'habilidad', 'index': 'arcana'},
                ),
                levelUpOptionJson(
                  'history',
                  'History',
                  requires: {'choiceKey': 'habilidad', 'index': 'history'},
                ),
              ],
            ),
          ],
        ),
      );
      await levelUpNext(tester);
      await levelUpWriteHp(tester, '6');
      await levelUpNext(tester);
      await levelUpTapKey(tester, 'levelup-option-habilidad-arcana');
      await levelUpNext(tester);

      expect(find.byKey(const Key('levelup-option-pericia-athletics')), findsOneWidget);
      expect(find.byKey(const Key('levelup-option-pericia-arcana')), findsOneWidget);
      expect(find.byKey(const Key('levelup-option-pericia-history')), findsNothing);
      await levelUpTapKey(tester, 'levelup-option-pericia-arcana');
      await levelUpNext(tester);
      await levelUpTapKey(tester, 'levelup-confirm');
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      expect(characters.levelUpBodies.single['choices'], [
        {
          'key': 'habilidad',
          'selected': ['arcana'],
        },
        {
          'key': 'pericia',
          'selected': ['arcana'],
        },
      ]);
    });

    testWidgets('the sheet choices show the cost of the option', (tester) async {
      final character =
          levelUpCharacterJson(
              pendingLevelUpTo: null,
              choices: [
                {
                  'level': 2,
                  'classIndex': 'fighter',
                  'key': 'tecnica',
                  'name': 'Técnica',
                  'kind': 'OptionSet',
                  'selected': [
                    {'index': 'golpe-sereno', 'name': 'Golpe sereno'},
                  ],
                  'replaced': <Object>[],
                },
              ],
            )
            ..['optionCosts'] = [
              {
                'index': 'golpe-sereno',
                'name': 'Golpe sereno',
                'resource': 'ki',
                'resourceName': 'Ki',
                'amount': 2,
              },
            ];
      await pumpRealApp(
        tester,
        location: '/characters/ch1',
        fakes: AppFakes(characters: FakeCharactersRepository(characters: [character])),
      );
      await openDetailTab(tester, 'tab-traits');

      final section = find.byKey(const Key('sheet-choices'));
      expect(
        find.descendant(of: section, matching: find.text('Golpe sereno (2 Ki)')),
        findsOneWidget,
      );
    });
  });
}

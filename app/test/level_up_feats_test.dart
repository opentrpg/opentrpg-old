import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/arrow_text.dart';
import 'level_up_plans_fixtures.dart';
import 'level_up_fixtures.dart';

void main() {
  group('Level-up wizard', () {
    testWidgets('Spells with a school filter: shows the reason of the ineligible ones', (
      tester,
    ) async {
      const reason = 'Solo abjuración o evocación salvo en los niveles 3, 8, 14 y 20';
      await pumpLevelUp(
        tester,
        plan: levelUpPlanJson(
          targetLevel: 4,
          classLevel: 4,
          choices: [
            levelUpChoiceJson(
              'conjuros',
              'Conjuros rúnicos',
              'SpellsKnown',
              options: [
                levelUpOptionJson('runas-ejemplo-proyectil', 'Proyectil rúnico', spellLevel: 1),
                levelUpOptionJson(
                  'runas-ejemplo-encanto',
                  'Encanto rúnico',
                  spellLevel: 1,
                  eligible: false,
                  reason: reason,
                ),
              ],
            ),
          ],
        ),
        character: levelUpCharacterJson(pendingLevelUpTo: 4),
      );
      await levelUpNext(tester);
      await levelUpWriteHp(tester, '5');
      await levelUpNext(tester);

      expect(find.byKey(const Key('levelup-reason-runas-ejemplo-encanto')), findsOneWidget);
      expect(find.text(reason), findsOneWidget);
      expect(find.byKey(const Key('levelup-reason-runas-ejemplo-proyectil')), findsNothing);
    });

    testWidgets('Feat: shows the reason of the ineligible ones and asks for the ability', (
      tester,
    ) async {
      final (:characters, router: _) = await pumpLevelUp(
        tester,
        plan: improvementLevelUpPlan(),
        character: levelUpCharacterJson(pendingLevelUpTo: 4),
      );
      await levelUpNext(tester);
      await levelUpWriteHp(tester, '5');
      await levelUpNext(tester);

      await levelUpTapKey(tester, 'levelup-tab-feat');
      expect(find.byKey(const Key('levelup-reason-grappler')), findsOneWidget);
      expect(find.text('Requiere Fuerza 13.'), findsOneWidget);
      expect(findArrowText('PG máx 28 → 32'), findsOneWidget);

      await levelUpTapKey(tester, 'levelup-option-asi-grappler');
      await levelUpNext(tester);
      expect(levelUpError('Choose a feat'), findsOneWidget);

      await levelUpTapKey(tester, 'levelup-option-asi-sturdy');
      expect(find.byKey(const Key('levelup-feat-ability-str')), findsOneWidget);
      await levelUpNext(tester);
      expect(levelUpError('Choose the ability that Sturdy raises'), findsOneWidget);

      await levelUpTapKey(tester, 'levelup-feat-ability-con');
      await levelUpNext(tester);
      expect(find.text('Sturdy (+1 Con)'), findsOneWidget);

      await levelUpTapKey(tester, 'levelup-confirm');
      expect(characters.levelUpBodies.single, {
        'classIndex': 'fighter',
        'hitPointsRolled': 5,
        'choices': [
          {
            'key': 'asi',
            'selected': {'feat': 'sturdy', 'ability': 'con'},
          },
        ],
      });
    });

    testWidgets('a feat that removes a saving throw to choose asks for it and sends it', (
      tester,
    ) async {
      final (:characters, router: _) = await pumpLevelUp(
        tester,
        plan: levelUpPlanJson(
          targetLevel: 4,
          classLevel: 4,
          choices: [
            levelUpChoiceJson(
              'asi',
              'Ability Score Improvement',
              'AsiOrFeat',
              options: [
                {
                  ...levelUpOptionJson('brio-ejemplo-renuncia', 'Renuncia de ejemplo'),
                  'removeSavingThrows': {
                    'choose': 1,
                    'from': ['str', 'con'],
                  },
                },
              ],
            ),
          ],
        ),
        character: levelUpCharacterJson(pendingLevelUpTo: 4),
      );
      await levelUpNext(tester);
      await levelUpWriteHp(tester, '5');
      await levelUpNext(tester);

      await levelUpTapKey(tester, 'levelup-tab-feat');
      await levelUpTapKey(tester, 'levelup-option-asi-brio-ejemplo-renuncia');
      expect(find.byKey(const Key('levelup-removed-saves-title')), findsOneWidget);
      expect(find.byKey(const Key('levelup-removed-save-dex')), findsNothing);
      await levelUpNext(tester);
      expect(
        levelUpError('Choose the saving throw you lose with Renuncia de ejemplo'),
        findsOneWidget,
      );

      await levelUpTapKey(tester, 'levelup-removed-save-con');
      await levelUpTapKey(tester, 'levelup-removed-save-str');
      await levelUpNext(tester);
      await levelUpTapKey(tester, 'levelup-confirm');
      expect(characters.levelUpBodies.single['choices'], [
        {
          'key': 'asi',
          'selected': {
            'feat': 'brio-ejemplo-renuncia',
            'removedSavingThrows': ['con'],
          },
        },
      ]);
    });
  });
}

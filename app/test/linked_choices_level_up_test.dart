import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';

import 'level_up_fixtures.dart';
import 'level_up_plans_fixtures.dart';
import 'linked_choices_fixtures.dart';

const _feat = 'vinculos-ejemplo-dote-tenaz';
const _save = '$_feat/salvacion';
const _school = 'vinculos-ejemplo-gremio-marea/escuela';
const _style = 'vinculos-ejemplo-gremio-marea/estilo';

Future<void> _toChoices(WidgetTester tester) async {
  await levelUpNext(tester);
  await levelUpWriteHp(tester, '5');
  await levelUpNext(tester);
}

void main() {
  group('linked choices in the level-up wizard', () {
    test('the plan reads linkedTo and parent', () {
      final same = LevelUpChoice.fromJson(linkedFeatChoicesJson()[1]);
      expect((same.linkedTo?.choiceKey, same.linkedTo?.isSame, same.required), ('asi', true, 0));
      expect(same.kind, LevelChoiceKind.savingThrow);
      final style = LevelUpChoice.fromJson(linkedWithinChoicesJson()[2]);
      expect((style.linkedTo?.choiceKey, style.linkedTo?.isWithin), (_school, true));
      expect(style.option('vinculos-ejemplo-estilo-ola')?.parent, 'vinculos-ejemplo-escuela-marea');
      expect(LevelUpChoice.fromJson(linkedWithinChoicesJson()[1]).linkedTo, isNull);
    });

    testWidgets('a same choice shows the ability of the feat, locked, and is not sent', (
      tester,
    ) async {
      final (:characters, router: _) = await pumpLevelUp(
        tester,
        plan: levelUpPlanJson(targetLevel: 4, classLevel: 4, choices: linkedFeatChoicesJson()),
        character: levelUpCharacterJson(pendingLevelUpTo: 4),
      );
      await _toChoices(tester);
      await levelUpTapKey(tester, 'levelup-tab-feat');
      await levelUpTapKey(tester, 'levelup-option-asi-$_feat');
      await levelUpTapKey(tester, 'levelup-feat-ability-wis');
      await levelUpNext(tester);

      expect(find.text('Wisdom, taken from «Ability Score Improvement»'), findsOneWidget);
      expect(find.byKey(const Key('levelup-option-$_save-wis')), findsNothing);
      await levelUpNext(tester);
      await levelUpTapKey(tester, 'levelup-confirm');
      expect(characters.levelUpBodies.single['choices'], [
        {
          'key': 'asi',
          'selected': {'feat': _feat, 'ability': 'wis'},
        },
      ]);
    });

    testWidgets(
      'a within choice offers the options under the linked answer and clears a stale one',
      (tester) async {
        await pumpLevelUp(
          tester,
          plan: levelUpPlanJson(targetLevel: 2, classLevel: 2, choices: linkedWithinChoicesJson()),
          character: levelUpCharacterJson(pendingLevelUpTo: 2),
        );
        await _toChoices(tester);
        await levelUpTapKey(tester, 'levelup-option-gremio-vinculos-ejemplo-gremio-marea');
        await levelUpNext(tester);
        await levelUpTapKey(tester, 'levelup-option-$_school-vinculos-ejemplo-escuela-marea');
        await levelUpNext(tester);

        expect(find.text('Only the options under your answer in «escuela».'), findsOneWidget);
        expect(
          find.byKey(const Key('levelup-option-$_style-vinculos-ejemplo-estilo-ola')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('levelup-option-$_style-vinculos-ejemplo-estilo-brasa')),
          findsNothing,
        );
        await levelUpTapKey(tester, 'levelup-option-$_style-vinculos-ejemplo-estilo-ola');
        expect(find.text('1 of 1'), findsOneWidget);

        await levelUpTapKey(tester, 'levelup-back');
        await levelUpTapKey(tester, 'levelup-option-$_school-vinculos-ejemplo-escuela-ceniza');
        await levelUpNext(tester);
        expect(find.text('0 of 1'), findsOneWidget);
        expect(
          find.byKey(const Key('levelup-option-$_style-vinculos-ejemplo-estilo-brasa')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('levelup-option-$_style-vinculos-ejemplo-estilo-ola')),
          findsNothing,
        );
      },
    );
  });
}

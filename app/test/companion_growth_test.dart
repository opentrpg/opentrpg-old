import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'companion_fixtures.dart';
import 'companion_growth_fixtures.dart';
import 'helpers/character_fakes.dart';

FakeCharactersRepository _repo(Map<String, dynamic> feature, [Map<String, dynamic>? companion]) =>
    FakeCharactersRepository(
      characters: [
        {
          ...makeCharacterJson(status: 'Active', combat: makeCombatJson()),
          'companionFeature': feature,
          'companionPending': companion == null,
          'companion': ?companion,
          'companions': [?companion],
        },
      ],
    );

void main() {
  testWidgets('a cohort shows its archetype, explains its hit dice and asks the new dice', (
    tester,
  ) async {
    final characters = _repo(cohortFeatureJson(), cohortCompanionJson());
    await pumpCompanion(tester, characters: characters);

    expect(find.text('Archetype: Vigía · Hit dice 3d8'), findsOneWidget);
    expect(find.byKey(const Key('companion-feature-2')), findsOneWidget);
    await tapCompanion(tester, 'stat-companion.hitPointsMax');
    expect(find.text('Hit dice 3d8 (rolled)'), findsOneWidget);
    expect(find.text('(owner:classLevel-1)*self:mod:con'), findsOneWidget);
    await tester.tapAt(const Offset(400, 10));
    await tester.pumpAndSettle();

    await tapCompanion(tester, 'companion-hit-dice');
    expect(find.text('Hit dice roll (1d8)'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('companion-hit-dice-value')), '9');
    await tester.tap(find.byKey(const Key('companion-hit-dice-save')));
    await tester.pumpAndSettle();
    expect(find.text('Enter a total between 1 and 8.'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('companion-hit-dice-value')), '5');
    await tester.tap(find.byKey(const Key('companion-hit-dice-save')));
    await tester.pumpAndSettle();

    expect(characters.companionChoices.single, (beastIndex: 'guard', name: 'Brunilda'));
    expect(characters.companionChoiceDetails.single, (
      ability: null,
      archetype: 'vigia',
      hitDiceRolled: 17,
    ));
  });
  testWidgets('the owner spends the improvements the cohort earned', (tester) async {
    final characters = _repo(cohortFeatureJson(), cohortCompanionJson());
    await pumpCompanion(tester, characters: characters);

    expect(find.text('Ability improvements (1)'), findsOneWidget);
    await tapCompanion(tester, 'companion-improvements');
    expect(find.textContaining('2 points left'), findsOneWidget);
    await tester.tap(find.byKey(const Key('companion-improve-con-plus')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<FilledButton>(find.byKey(const Key('companion-improvements-save'))).onPressed,
      isNull,
    );
    await tester.tap(find.byKey(const Key('companion-improve-str-plus')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('companion-improvements-save')));
    await tester.pumpAndSettle();

    expect(characters.companionImprovements.single, {'con': 1, 'str': 1});
  });
  testWidgets('choosing a thrall asks the shared ability and the card explains it', (tester) async {
    final characters = _repo(thrallFeatureJson());
    await pumpCompanion(tester, characters: characters);

    await tapCompanion(tester, 'companion-choose');
    await tester.tap(find.byKey(const Key('companion-creature-sequito-ejemplo-titere')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('companion-name-save')));
    await tester.pumpAndSettle();
    expect(find.text('Companion choices'), findsOneWidget);
    await tester.tap(find.byKey(const Key('companion-ability-wis')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('companion-choices-save')));
    await tester.pumpAndSettle();

    expect(characters.companionChoices.single.beastIndex, 'sequito-ejemplo-titere');
    expect(characters.companionChoiceDetails.single.ability, 'wis');
  });
  testWidgets('a thrall shows its attack from the owner proficiency and ability', (tester) async {
    await pumpCompanion(tester, characters: _repo(thrallFeatureJson(), thrallCompanionJson()));

    expect(find.text('Ability: Intelligence'), findsOneWidget);
    await tapCompanion(tester, 'stat-companion.attack.0');
    expect(find.text('Character proficiency'), findsOneWidget);
    expect(find.text('Character Intelligence'), findsOneWidget);
  });
}

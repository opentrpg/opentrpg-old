import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'level_up_fixtures.dart';

void main() {
  group('Sheet · Choices', () {
    testWidgets('Features lists the feats with their text, level and ability', (tester) async {
      final characters = FakeCharactersRepository(
        characters: [
          levelUpCharacterJson(pendingLevelUpTo: null)
            ..['feats'] = [
              {
                'index': 'grappler',
                'name': 'Grappler',
                'description': ['You have developed the skills necessary to hold your own.'],
                'prerequisitesText': 'Strength 13 or higher',
                'ability': null,
                'level': 4,
                'classIndex': 'fighter',
              },
              {
                'index': 'pack-feat-athlete',
                'name': 'Athlete',
                'description': <Object>[],
                'ability': 'str',
                'level': 0,
                'classIndex': null,
              },
            ],
        ],
      );
      await pumpRealApp(
        tester,
        location: '/characters/ch1',
        fakes: AppFakes(characters: characters),
      );
      await openDetailTab(tester, 'tab-traits');

      final section = find.byKey(const Key('sheet-feats'));
      await tester.scrollUntilVisible(
        section,
        200,
        scrollable: find.descendant(
          of: find.byKey(const Key('sheet-tab-list')),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.descendant(of: section, matching: find.text('FEATS')), findsOneWidget);
      expect(find.descendant(of: section, matching: find.text('Grappler')), findsOneWidget);
      expect(find.descendant(of: section, matching: find.text('Level 4')), findsOneWidget);
      expect(
        find.descendant(of: section, matching: find.text('Race or background · +1 Str')),
        findsOneWidget,
      );

      await levelUpTap(tester, find.text('Grappler'));
      expect(find.text('Requirement: Strength 13 or higher'), findsOneWidget);
      expect(
        find.text('You have developed the skills necessary to hold your own.'),
        findsOneWidget,
      );

      await levelUpTap(tester, find.text('Athlete'));
      expect(find.text('This feat is no longer in the catalog.'), findsOneWidget);
    });

    testWidgets('lists the choices by level with the chosen names', (tester) async {
      final characters = FakeCharactersRepository(
        characters: [
          levelUpCharacterJson(
            pendingLevelUpTo: null,
            choices: [
              {
                'level': 4,
                'classIndex': 'fighter',
                'key': 'asi',
                'name': 'Ability Score Improvement',
                'kind': 'AsiOrFeat',
                'selected': <Object>[],
                'replaced': <Object>[],
                'asi': {'str': 1, 'dex': 1},
              },
              {
                'level': 1,
                'classIndex': 'fighter',
                'key': 'fighting-style',
                'name': 'Fighting Style',
                'kind': 'OptionSet',
                'selected': [
                  {'index': 'defense', 'name': 'Defense'},
                ],
                'replaced': <Object>[],
              },
            ],
          ),
        ],
      );
      await pumpRealApp(
        tester,
        location: '/characters/ch1',
        fakes: AppFakes(characters: characters),
      );
      await openDetailTab(tester, 'tab-traits');

      final section = find.byKey(const Key('sheet-choices'));
      expect(section, findsOneWidget);
      expect(find.descendant(of: section, matching: find.text('Level 1')), findsOneWidget);
      expect(find.descendant(of: section, matching: find.text('Defense')), findsOneWidget);
      expect(find.descendant(of: section, matching: find.text('Level 4')), findsOneWidget);
      expect(find.descendant(of: section, matching: find.text('+1 Str, +1 Dex')), findsOneWidget);
    });
  });
}

import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';

import 'helpers/character_fakes.dart';
import 'height_weight_fixtures.dart';

void main() {
  group('sheet', () {
    testWidgets('the summary shows the height and weight line', (tester) async {
      await pumpHeightWeight(
        tester,
        location: '/characters/ch1',
        characters: [
          {...makeCharacterJson(status: 'Active'), 'heightInches': 67, 'weightPounds': 165},
        ],
      );
      await tapHeightWeight(tester, find.byKey(const Key('tab-summary')));

      expect(find.byKey(const Key('summary-height-weight')), findsOneWidget);
      expect(
        find.textContaining('5\' 7" (170 cm) · 165 lb (75 kg)', findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('the editor rolls with the race table and the player saves without approval', (
      tester,
    ) async {
      final repository = await pumpHeightWeight(
        tester,
        location: '/characters/ch1/edit',
        characters: [
          {
            ...makeCharacterJson(status: 'Active'),
            'raceIndex': 'folk',
            'subraceIndex': 'tall-folk',
          },
        ],
      );

      expect(find.byKey(const Key('editor-no-height-weight-table')), findsNothing);
      await tapHeightWeight(tester, find.byKey(const Key('editor-roll-height-weight')));
      expect(fieldText(tester, 'editor-height'), '68');
      expect(fieldText(tester, 'editor-weight'), '128');

      await tapHeightWeight(tester, find.byKey(const Key('editor-save')));
      expect(repository.patches.single.toJson(), {'heightInches': 68, 'weightPounds': 128});
      expect(find.text('Sheet saved.'), findsOneWidget);
    });

    testWidgets('the editor warns that the race has no table', (tester) async {
      await pumpHeightWeight(
        tester,
        location: '/characters/ch1/edit',
        characters: [
          {...makeCharacterJson(status: 'Active'), 'raceIndex': 'human'},
        ],
      );

      expect(find.byKey(const Key('editor-roll-height-weight')), findsNothing);
      expect(find.byKey(const Key('editor-no-height-weight-table')), findsOneWidget);
    });

    testWidgets('emptying a field clears it', (tester) async {
      final repository = await pumpHeightWeight(
        tester,
        location: '/characters/ch1/edit',
        characters: [
          {...makeCharacterJson(), 'heightInches': 67, 'weightPounds': 165},
        ],
      );

      expect(find.byKey(const Key('editor-roll-height-weight')), findsNothing);
      await tester.enterText(find.byKey(const Key('editor-weight')), '');
      await tapHeightWeight(tester, find.byKey(const Key('editor-save')));
      expect(repository.patches.single.toJson(), {'weightPounds': null});
    });
  });

  testWidgets('the race detail shows the table', (tester) async {
    await pumpHeightWeight(tester, location: '/compendium/races/folk');

    expect(find.byKey(const Key('race-height-weight')), findsOneWidget);
    expect(
      find.textContaining('base 4\' 2" + 2d8; 100 lb × 2d4', findRichText: true),
      findsOneWidget,
    );
    expect(find.byKey(const Key('subrace-height-weight-tall-folk')), findsOneWidget);
    expect(find.byKey(const Key('subrace-height-weight-short-folk')), findsNothing);
  });
}

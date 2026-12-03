import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'characters_fixtures.dart';

void main() {
  group('detailed sheet', () {
    testWidgets('spells show the race section with its DC, attack and uses', (tester) async {
      final repository = FakeCharactersRepository(
        characters: [
          makeCharacterJson(
            spells: [
              {
                'spellIndex': 'glimmer',
                'classIndex': 'race',
                'isPrepared': true,
                'alwaysPrepared': true,
                'spellName': 'Glimmer',
                'spellLevel': 0,
              },
              {
                'spellIndex': 'veil-of-dusk',
                'classIndex': 'race',
                'isPrepared': true,
                'alwaysPrepared': true,
                'spellName': 'Veil of Dusk',
                'spellLevel': 1,
              },
            ],
            spellcasting: [
              {'classIndex': 'race', 'ability': 'cha', 'saveDc': 11, 'attackBonus': 3},
            ],
            breakdowns: {
              'spellSaveDc.race': {
                'total': 11,
                'parts': [
                  {'source': 'base', 'label': 'Base', 'value': 8},
                  {'source': 'proficiency', 'label': 'Competencia', 'value': 2},
                  {'source': 'ability', 'label': 'Carisma', 'value': 1},
                ],
              },
            },
            resources: [
              {
                'id': 'r1',
                'key': 'race.veil-of-dusk',
                'name': 'Veil of Dusk',
                'max': 1,
                'used': 0,
                'recharge': 'LongRest',
                'isAuto': true,
              },
            ],
          ),
        ],
      );
      await pumpCharactersApp(tester, characters: repository, location: '/characters/ch1');

      await openDetailTab(tester, 'tab-spells');

      final section = find.byKey(const Key('spells-race'));
      expect(section, findsOneWidget);
      expect(find.descendant(of: section, matching: find.text('RACE')), findsOneWidget);
      expect(find.descendant(of: section, matching: find.text('Race: ')), findsOneWidget);
      expect(find.descendant(of: section, matching: find.text('11')), findsOneWidget);
      expect(find.descendant(of: section, matching: find.text('+3')), findsOneWidget);
      expect(find.byKey(const Key('spell-race-glimmer')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('spell-race-veil-of-dusk')),
          matching: find.text('Level 1 · 1 of 1 use per long rest'),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('spell-glimmer')), findsNothing);
      expect(find.text('Always prepared'), findsNWidgets(2));

      await tapAndSettle(tester, find.descendant(of: section, matching: find.text('11')));
      expect(find.text('Carisma'), findsOneWidget);
    });

    testWidgets('spells show the maximum known spells of a casting class by subclass', (
      tester,
    ) async {
      final repository = FakeCharactersRepository(
        characters: [
          makeCharacterJson(
            spellcasting: [
              {
                'classIndex': 'fighter',
                'ability': 'int',
                'saveDc': 12,
                'attackBonus': 4,
                'spellsKnownMax': 3,
                'cantripsKnownMax': 2,
              },
            ],
          ),
        ],
      );
      await pumpCharactersApp(tester, characters: repository, location: '/characters/ch1');

      await openDetailTab(tester, 'tab-spells');

      expect(find.text('Fighter: '), findsOneWidget);
      expect(find.text(' · Known max. 3'), findsOneWidget);
      expect(find.text(' · Cantrips max. 2'), findsOneWidget);
    });

    testWidgets('a pack class is named by its class name, never by its index', (tester) async {
      final repository = FakeCharactersRepository(
        characters: [
          makeCharacterJson(
            classes: [
              {'classIndex': 'sample-pack-tinkerer', 'className': 'Tinkerer', 'level': 3},
            ],
            spells: [
              {
                'spellIndex': 'mending',
                'classIndex': 'sample-pack-tinkerer',
                'isPrepared': true,
                'alwaysPrepared': true,
                'spellName': 'Mending',
                'spellLevel': 0,
              },
            ],
            spellcasting: [
              {'classIndex': 'sample-pack-tinkerer', 'ability': 'int', 'saveDc': 12, 'attackBonus': 4},
            ],
          ),
        ],
      );
      await pumpCharactersApp(tester, characters: repository, location: '/characters/ch1');

      await openDetailTab(tester, 'tab-spells');

      expect(find.text('Tinkerer: '), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('spell-mending')),
          matching: find.textContaining('Tinkerer'),
        ),
        findsOneWidget,
      );
      expect(find.textContaining('Sample pack'), findsNothing);
    });

    testWidgets('without racial spells there is no race section', (tester) async {
      final repository = FakeCharactersRepository(
        characters: [
          makeCharacterJson(
            spells: [
              {
                'spellIndex': 'fire-bolt',
                'classIndex': 'wizard',
                'isPrepared': true,
                'alwaysPrepared': false,
              },
            ],
          ),
        ],
      );
      await pumpCharactersApp(tester, characters: repository, location: '/characters/ch1');

      await openDetailTab(tester, 'tab-spells');

      expect(find.byKey(const Key('spells-race')), findsNothing);
      expect(find.byKey(const Key('spell-fire-bolt')), findsOneWidget);
    });
  });
}

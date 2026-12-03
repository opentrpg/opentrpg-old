import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/catalog/data/beast_models.dart';
import 'package:opentrpg_dnd5e/characters/data/companion/companion_character.dart';
import 'package:opentrpg_dnd5e/characters/ui/character_tabs.dart';
import 'package:opentrpg_dnd5e/l10n/dnd5e_l10n.dart';

import 'sheet_rules_fixtures.dart';

void main() {
  final l = lookupDnd5eLocalizations(const Locale('en'));
  const speeds = {
    'walk': {'value': 30, 'tags': <String>[]},
    'fly': {
      'value': 40,
      'tags': ['hover', 'only-in-water'],
    },
  };

  group('movement tags', () {
    test('a creature reads the speed with its tags and shows them next to it', () {
      final beast = BeastSummary.fromJson({'index': 'b', 'name': 'B', 'speeds': speeds});
      expect(beast.speeds, {'walk': 30, 'fly': 40});
      expect(beast.speedTags, {
        'fly': ['hover', 'only-in-water'],
      });
      expect(beast.flies, isTrue);
      expect(
        formatBeastSpeeds(l, beast.speeds, beast.speedTags),
        '30 ft., fly 40 ft. (hover, only in water)',
      );
      expect(formatBeastSpeeds(l, {'walk': 25}), '25 ft.');
    });

    test('a companion reads the same shape', () {
      final companion = CharacterCompanion.fromJson({
        'id': 'c',
        'beastIndex': 'b',
        'name': 'C',
        'speeds': speeds,
      });
      expect(companion.speeds['fly'], 40);
      expect(companion.speedTags['fly'], ['hover', 'only-in-water']);
      expect(companion.speedTags.containsKey('walk'), isFalse);
    });

    testWidgets('the sheet shows the tags of an extra speed', (tester) async {
      final c = sheetRulesCharacter(
        sheetExtra: {
          'speeds': {
            'fly': {
              'value': 20,
              'tags': ['hover'],
            },
            'swim': {'value': 30, 'tags': <String>[]},
          },
        },
      );
      await pumpSheetTab(tester, SummaryTab(character: c));

      expect(find.byKey(const Key('tile-speed-fly')), findsOneWidget);
      expect(find.text('Fly (hover)'), findsOneWidget);
      expect(find.text('Swim'), findsOneWidget);
    });
  });
}

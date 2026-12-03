import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';

import 'helpers/catalog_creation_fake.dart';
import 'helpers/character_fakes.dart';
import 'characters_fixtures.dart';

void main() {
  group('sheet editor', () {
    testWidgets('point buy uses the declared method and its invented costs', (tester) async {
      final repository = FakeCharactersRepository(characters: [makeCharacterJson()]);
      await pumpCharactersApp(
        tester,
        characters: repository,
        location: '/characters/ch1/edit',
        catalog: buildCharactersCatalog()..abilityScoreMethodList = const [inventedPointBuy],
      );

      await tapAndSettle(tester, find.byKey(const Key('editor-point-buy-test-buy')));
      expect(find.text('Invented buy'), findsWidgets);
      expect(find.text('Points left: 12 / 12'), findsOneWidget);
      for (var i = 0; i < 5; i++) {
        await tester.tap(find.byKey(const Key('point-buy-plus-str')));
        await tester.pump();
      }
      expect(find.text('Points left: 7 / 12'), findsOneWidget);
      expect(
        tester.widget<IconButton>(find.byKey(const Key('point-buy-plus-str'))).onPressed,
        isNull,
      );
      await tester.tap(find.byKey(const Key('point-buy-apply')));
      await tester.pumpAndSettle();

      expect(
        tester.widget<TextFormField>(find.byKey(const Key('base-str'))).controller!.text,
        '11',
      );
      expect(tester.widget<TextFormField>(find.byKey(const Key('base-dex'))).controller!.text, '6');
    });

    testWidgets('without a declared point buy there is no point buy button', (tester) async {
      final repository = FakeCharactersRepository(characters: [makeCharacterJson()]);
      await pumpCharactersApp(tester, characters: repository, location: '/characters/ch1/edit');
      expect(find.byKey(const Key('base-str')), findsOneWidget);
      expect(find.byIcon(Icons.calculate_outlined), findsNothing);
    });

    testWidgets('choosing the main class marks its saves and adds the level', (tester) async {
      final repository = FakeCharactersRepository(characters: [makeCharacterJson()]);
      await pumpCharactersApp(tester, characters: repository, location: '/characters/ch1/edit');

      expect(find.text('Total level: 3'), findsOneWidget);
      await tapAndSettle(tester, find.byKey(const Key('class-select-0')));
      await tester.tap(find.text('Wizard').last);
      await tester.pumpAndSettle();

      expect(tester.widget<FilterChip>(find.byKey(const Key('save-prof-int'))).selected, isTrue);
      expect(tester.widget<FilterChip>(find.byKey(const Key('save-prof-str'))).selected, isFalse);

      await tapAndSettle(tester, find.byKey(const Key('editor-add-class')));
      expect(find.byKey(const Key('class-select-1')), findsOneWidget);
      expect(find.text('Total level: 4'), findsOneWidget);
      await tapAndSettle(tester, find.byKey(const Key('class-remove-1')));
      expect(find.text('Total level: 3'), findsOneWidget);
    });

    testWidgets('modified lists are sent in full; the others are not', (tester) async {
      final repository = FakeCharactersRepository(characters: [makeCharacterJson()]);
      await pumpCharactersApp(tester, characters: repository, location: '/characters/ch1/edit');

      await tapAndSettle(tester, find.byKey(const Key('skill-prof-stealth')));
      await tapAndSettle(tester, find.byKey(const Key('skill-exp-stealth')));
      await tapAndSettle(tester, find.byKey(const Key('editor-add-override')));
      await tester.enterText(find.byKey(const Key('override-value-0')), '18');
      await tester.enterText(find.byKey(const Key('override-note-0')), 'Bendición');
      await tester.enterText(find.byKey(const Key('editor-gold')), '20,5');
      await tapAndSettle(tester, find.byKey(const Key('editor-save-bottom')));

      final json = repository.patches.single.toJson();
      expect(json.keys.toSet(), {'proficiencies', 'overrides', 'copperPieces'});
      expect(json['copperPieces'], 2050);
      expect(json['overrides'], [
        {'field': 'hitPointsMax', 'value': 18, 'note': 'Bendición'},
      ]);
      expect(json['proficiencies'], [
        {'type': 'Skill', 'key': 'stealth', 'expertise': true},
      ]);
    });

    testWidgets('in manual mode the maximum HP is typed in place', (tester) async {
      final repository = FakeCharactersRepository(characters: [makeCharacterJson()]);
      await pumpCharactersApp(tester, characters: repository, location: '/characters/ch1/edit');

      expect(find.byKey(const Key('editor-hp-max')), findsNothing);
      await tapAndSettle(
        tester,
        find.descendant(of: find.byKey(const Key('editor-hp-mode')), matching: find.text('Manual')),
      );
      final field = find.byKey(const Key('editor-hp-max'));
      expect(field, findsOneWidget);
      expect(find.byKey(const Key('override-value-0')), findsNothing);
      await tester.enterText(field, '42');
      await tapAndSettle(tester, find.byKey(const Key('editor-save-bottom')));

      final json = repository.patches.single.toJson();
      final overrides = (json['overrides'] as List).cast<Map<String, dynamic>>();
      expect(overrides.single['field'], 'hitPointsMax');
      expect(overrides.single['value'], 42);
      expect(json['hpMode'], isNotNull);
    });

    testWidgets('the spellcasting ability can be overridden per class', (tester) async {
      final repository = FakeCharactersRepository(
        characters: [
          makeCharacterJson(
            classes: [
              {'classIndex': 'wizard', 'className': 'Wizard', 'level': 3},
            ],
            spellcasting: [
              {'classIndex': 'wizard', 'ability': 'wis', 'saveDc': 11, 'attackBonus': 3},
            ],
            overrides: [
              {'field': 'spellcastingAbility.wizard', 'value': 5, 'note': 'Regla de mesa'},
            ],
          ),
        ],
      );
      await pumpCharactersApp(tester, characters: repository, location: '/characters/ch1/edit');

      expect(find.text('Spellcasting ability (Wizard)'), findsOneWidget);
      expect(find.textContaining('5 Wisdom'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('override-value-0')), '4');
      await tapAndSettle(tester, find.byKey(const Key('editor-save-bottom')));

      expect(repository.patches.single.toJson()['overrides'], [
        {'field': 'spellcastingAbility.wizard', 'value': 4, 'note': 'Regla de mesa'},
      ]);
    });
  });
}

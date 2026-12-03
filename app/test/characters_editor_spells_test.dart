import 'package:flutter/material.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';

import 'helpers/character_fakes.dart';
import 'characters_fixtures.dart';

void main() {
  group('sheet editor', () {
    testWidgets('the spell finder filters by maximum level and adds the chosen one', (
      tester,
    ) async {
      final repository = FakeCharactersRepository(
        characters: [
          makeCharacterJson(
            classes: [
              {'classIndex': 'wizard', 'className': 'Wizard', 'level': 1},
            ],
          ),
        ],
      );
      await pumpCharactersApp(tester, characters: repository, location: '/characters/ch1/edit');

      await tapAndSettle(tester, find.byKey(const Key('editor-add-spell')));
      expect(find.byKey(const Key('picker-spell-fire-bolt')), findsOneWidget);
      expect(find.byKey(const Key('picker-spell-magic-missile')), findsOneWidget);
      expect(find.byKey(const Key('picker-spell-fireball')), findsNothing);

      await tester.tap(find.byKey(const Key('picker-spell-magic-missile')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('spell-picker-done')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('spell-row-magic-missile')), findsOneWidget);

      await tapAndSettle(tester, find.byKey(const Key('spell-prepared-magic-missile')));
      await tapAndSettle(tester, find.byKey(const Key('editor-save-bottom')));

      expect(repository.patches.single.toJson(), {
        'spells': [
          {
            'spellIndex': 'magic-missile',
            'classIndex': 'wizard',
            'isPrepared': true,
            'alwaysPrepared': false,
          },
        ],
      });
    });

    testWidgets('without a casting class the spell finder does not open', (tester) async {
      final repository = FakeCharactersRepository(characters: [makeCharacterJson()]);
      await pumpCharactersApp(tester, characters: repository, location: '/characters/ch1/edit');

      await tapAndSettle(tester, find.byKey(const Key('editor-add-spell')));

      expect(find.text('Añade primero una clase que lance conjuros.'), findsOneWidget);
      expect(find.byKey(const Key('spell-picker-search')), findsNothing);
    });

    testWidgets('manual HP mode requires the maximum HP', (tester) async {
      final repository = FakeCharactersRepository(characters: [makeCharacterJson()]);
      await pumpCharactersApp(tester, characters: repository, location: '/characters/ch1/edit');

      await tapAndSettle(tester, find.text('Manual'));
      await tester.enterText(find.byKey(const Key('editor-hp-max')), '');
      await tapAndSettle(tester, find.byKey(const Key('editor-save-bottom')));

      expect(find.text('Introduce un número mayor que 0'), findsOneWidget);
      expect(repository.patches, isEmpty);
    });
  });
}

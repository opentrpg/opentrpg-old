import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';

import 'helpers/catalog_fakes.dart';
import 'helpers/character_fakes.dart';

import 'combat_layout_fixtures.dart';

void main() {
  group('spells granted with uses per rest', () {
    final shield = SpellDetail.fromJson(const {'index': 'shield', 'name': 'Shield', 'level': 1});
    final holdPerson = SpellDetail.fromJson(const {
      'index': 'hold-person',
      'name': 'Hold Person',
      'level': 2,
      'concentration': true,
    });
    final catalog = FakeCatalogRepository(
      spellDetails: {shield.index: shield, holdPerson.index: holdPerson},
    );

    FakeCharactersRepository granted({int used = 0}) => layoutRepo(
      spells: const [
        {'spellIndex': 'shield', 'classIndex': 'race'},
        {'spellIndex': 'hold-person', 'classIndex': 'race'},
      ],
      combat: makeCombatJson(
        spellSlots: [
          {'level': 1, 'max': 2, 'used': 0},
          {'level': 2, 'max': 1, 'used': 0},
        ],
        resources: [
          layoutResource('u1', 'Shield', key: 'race.shield', used: used),
          layoutResource('u2', 'Hold Person', key: 'race.hold-person', max: 2),
        ],
      ),
    );

    String text(WidgetTester tester, String key) =>
        tester.widget<Text>(find.byKey(Key(key))).data ?? '';

    testWidgets('"Cast" spends a use of the spell and not a slot', (tester) async {
      final repo = granted();
      await layoutPump(tester, characters: repo, catalog: catalog);
      expect(text(tester, 'spell-cost-shield'), '1/long rest');
      expect(text(tester, 'spell-cost-hold-person'), '2/long rest');
      expect(find.byKey(const Key('spell-level-shield')), findsNothing);

      await layoutTap(tester, 'spell-spend-shield');
      expect(repo.spellCasts.single, (
        spellIndex: 'shield',
        classIndex: 'race',
        level: 1,
        ritual: false,
      ));
      expect(repo.resourceSpends, [(id: 'u1', amount: 1)]);
      expect(repo.slotSpends, isEmpty);
      expect(find.text('Use of Shield spent (0 left).'), findsOneWidget);

      final cast = find.byKey(const Key('spell-spend-shield'));
      expect(tester.widget<ButtonStyleButton>(cast).onPressed, isNull);
      expect(
        find.descendant(of: cast, matching: find.text('No uses until long rest')),
        findsOneWidget,
      );
    });

    testWidgets('without uses the button is disabled from the start', (tester) async {
      final repo = granted(used: 1);
      await layoutPump(tester, characters: repo, catalog: catalog);
      final cast = find.byKey(const Key('spell-spend-shield'));
      expect(tester.widget<ButtonStyleButton>(cast).onPressed, isNull);
      expect(find.text('No uses until long rest'), findsOneWidget);
      expect(repo.spellCasts, isEmpty);
    });

    testWidgets('a granted concentration spell is concentrated on after spending the use', (
      tester,
    ) async {
      final repo = granted();
      await layoutPump(tester, characters: repo, catalog: catalog);
      await layoutTap(tester, 'spell-spend-hold-person');
      expect(repo.resourceSpends, [(id: 'u2', amount: 1)]);
      expect(repo.concentrationCalls, ['hold-person']);
      expect(
        find.text('Use of Hold Person spent (1 left). Concentrating on Hold Person.'),
        findsOneWidget,
      );
      expect(
        tester.widget<Text>(find.byKey(const Key('states-summary'))).data,
        'Concentración: Hold Person',
      );
    });
  });

  testWidgets('an at-will spell is cast without a slot even with none left', (tester) async {
    final speak = SpellDetail.fromJson(const {
      'index': 'speak-with-animals',
      'name': 'Speak with Animals',
      'level': 1,
    });
    final repo = layoutRepo(
      spells: const [
        {
          'spellIndex': 'speak-with-animals',
          'classIndex': 'warlock',
          'alwaysPrepared': true,
          'atWill': true,
        },
      ],
      combat: makeCombatJson(
        spellSlots: [
          {'level': 1, 'max': 2, 'used': 2},
        ],
      ),
    );
    await layoutPump(
      tester,
      characters: repo,
      catalog: FakeCatalogRepository(spellDetails: {speak.index: speak}),
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('spell-cost-speak-with-animals'))).data,
      'At will',
    );

    await layoutTap(tester, 'spell-spend-speak-with-animals');
    expect(repo.spellCasts.single.spellIndex, 'speak-with-animals');
    expect(repo.slotSpends, isEmpty);
    expect(find.text('Speak with Animals cast at will.'), findsOneWidget);
  });
}

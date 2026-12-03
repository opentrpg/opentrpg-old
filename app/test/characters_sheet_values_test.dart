import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/styled_card.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';

import 'helpers/character_fakes.dart';
import 'characters_fixtures.dart';

void main() {
  group('detailed sheet', () {
    testWidgets('shows the modifiers and computed values of the DTO', (tester) async {
      final repository = FakeCharactersRepository(characters: [makeCharacterJson()]);
      await pumpCharactersApp(tester, characters: repository, location: '/characters/ch1');

      Finder inCard(String key, String text) =>
          find.descendant(of: find.byKey(Key(key)), matching: find.text(text));

      expect(inCard('ability-str', '+3'), findsOneWidget);
      expect(inCard('ability-str', '16'), findsOneWidget);
      expect(inCard('ability-cha', '-1'), findsOneWidget);
      expect(inCard('tile-armor-class', '17'), findsOneWidget);
      expect(inCard('tile-initiative', '+2'), findsOneWidget);
      expect(inCard('tile-hp', '28'), findsOneWidget);
      expect(inCard('tile-hp-current', '20 / 28'), findsOneWidget);
      expect(inCard('tile-temp-hp', '3'), findsOneWidget);
      expect(inCard('tile-passive-perception', '11'), findsOneWidget);
      expect(inCard('save-str', '+5'), findsOneWidget);
      expect(find.byKey(const Key('save-proficient-str')), findsOneWidget);
      expect(find.byKey(const Key('save-plain-dex')), findsOneWidget);
      expect(find.text('Human · Fighter 3 · Level 3'), findsOneWidget);
    });

    testWidgets('combat has a fixed 3x2 grid of equal tiles (6 in a row when wide)', (
      tester,
    ) async {
      final repository = FakeCharactersRepository(characters: [makeCharacterJson()]);
      await pumpCharactersApp(tester, characters: repository, location: '/characters/ch1');

      const keys = [
        'tile-armor-class',
        'tile-initiative',
        'tile-speed',
        'tile-hp',
        'tile-passive-perception',
        'tile-proficiency',
      ];
      final grid = find.byKey(const Key('combat-grid'));
      for (final key in keys) {
        expect(
          find.descendant(of: grid, matching: find.byKey(Key(key))),
          findsOneWidget,
          reason: key,
        );
      }
      expect(find.descendant(of: grid, matching: find.byType(StyledCard)), findsNWidgets(9));
      expect(
        find.descendant(of: find.byKey(const Key('tile-hp')), matching: find.text('Max HP')),
        findsOneWidget,
      );

      for (final key in ['tile-hp-current', 'tile-temp-hp', 'tile-inspiration']) {
        expect(
          find.descendant(of: grid, matching: find.byKey(Key(key))),
          findsOneWidget,
          reason: key,
        );
      }

      Rect rect(String key) => tester.getRect(find.byKey(Key(key)));
      expect({for (final k in keys.take(5)) rect(k).top}.length, 1);
      expect(rect('tile-proficiency').top, greaterThan(rect('tile-armor-class').bottom));
      expect(rect('tile-proficiency').left, rect('tile-armor-class').left);
      expect(rect('tile-inspiration').top, rect('tile-proficiency').top);
      expect({for (final k in keys) rect(k).width.round()}.length, 1);

      tester.view.physicalSize = const Size(400, 900);
      await tester.pumpAndSettle();
      expect({for (final k in keys) rect(k).top}.length, 2);
      expect({for (final k in keys) rect(k).width.round()}.length, 1);
      expect({for (final k in keys) rect(k).height.round()}.length, 1);
      expect(rect(keys[0]).top, rect(keys[2]).top);
      expect(rect(keys[3]).top, greaterThan(rect(keys[0]).bottom - 1));
    });

    testWidgets('summary: current and temporary HP and inspiration close the combat grid', (
      tester,
    ) async {
      final repository = FakeCharactersRepository(characters: [makeCharacterJson()]);
      await pumpCharactersApp(tester, characters: repository, location: '/characters/ch1');
      tester.view.physicalSize = const Size(400, 2000);
      await tester.pumpAndSettle();

      const keys = ['tile-hp-current', 'tile-temp-hp', 'tile-inspiration'];
      final grid = find.byKey(const Key('combat-grid'));
      await tester.ensureVisible(grid);
      await tester.pumpAndSettle();
      for (final key in keys) {
        expect(
          find.descendant(of: grid, matching: find.byKey(Key(key))),
          findsOneWidget,
          reason: key,
        );
      }
      Rect rect(String key) => tester.getRect(find.byKey(Key(key)));
      expect({for (final k in keys) rect(k).top}.length, 1);
      expect({for (final k in keys) rect(k).width.round()}.length, 1);
      expect(rect(keys.first).width.round(), rect('tile-armor-class').width.round());
      expect(rect(keys.first).left, rect('tile-armor-class').left);
      expect(rect(keys.first).top, greaterThan(rect('tile-hp').bottom));
    });

    testWidgets('the override icon shows the note on long press', (tester) async {
      final repository = FakeCharactersRepository(
        characters: [
          makeCharacterJson(
            overriddenFields: ['armorClass'],
            overrides: [
              {'field': 'armorClass', 'value': 17, 'note': 'Armadura encantada'},
            ],
          ),
        ],
      );
      await pumpCharactersApp(tester, characters: repository, location: '/characters/ch1');

      expect(find.byKey(const Key('override-armorClass')), findsOneWidget);
      expect(find.byKey(const Key('override-speed')), findsNothing);
      await tester.longPress(find.byKey(const Key('override-armorClass')));
      await tester.pumpAndSettle();
      expect(find.text('Armadura encantada'), findsOneWidget);
    });

    test('CharacterSheet.fromJson reads breakdowns and itemEffects', () {
      final sheet = CharacterSheet.fromJson({
        'itemEffects': [
          {'itemName': 'Guantes ágiles', 'kind': 'AbilityBonus', 'target': 'dex', 'value': 3},
          {'itemName': 'Capa', 'kind': 'SaveBonus', 'target': null, 'value': 1},
        ],
        'breakdowns': {
          'ability.dex': makeBreakdownJson([('base', 'Base', 14), ('item', 'Guantes ágiles', 3)]),
          'armorClass': {'total': 12, 'parts': <Object>[]},
        },
      });
      expect(sheet.itemEffects, hasLength(2));
      expect(sheet.itemEffects.first.itemName, 'Guantes ágiles');
      expect(sheet.itemEffects.first.kind, 'AbilityBonus');
      expect(sheet.itemEffects.first.target, 'dex');
      expect(sheet.itemEffects.first.value, 3);
      expect(sheet.itemEffects.last.target, isNull);
      final dex = sheet.breakdown('ability.dex')!;
      expect(dex.total, 17);
      expect(dex.parts.map((p) => (p.source, p.label, p.value)), [
        ('base', 'Base', 14),
        ('item', 'Guantes ágiles', 3),
      ]);
      expect(dex.hasItemOrOverride, isTrue);
      expect(sheet.breakdown('armorClass')!.hasItemOrOverride, isFalse);
      expect(sheet.breakdown('speed'), isNull);
      final bare = CharacterSheet.fromJson(const {});
      expect(bare.itemEffects, isEmpty);
      expect(bare.breakdowns, isEmpty);
    });
  });
}

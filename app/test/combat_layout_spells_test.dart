import 'package:flutter/gestures.dart' show kSecondaryButton;
import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';

import 'helpers/catalog_fakes.dart';
import 'helpers/character_fakes.dart';
import 'helpers/combat_tabs.dart';

import 'combat_layout_fixtures.dart';

void main() {
  group('Spells tab', () {
    final detectMagic = SpellDetail.fromJson(const {
      'index': 'detect-magic',
      'name': 'Detect Magic',
      'level': 1,
      'ritual': true,
      'concentration': true,
    });
    final shield = SpellDetail.fromJson(const {'index': 'shield', 'name': 'Shield', 'level': 1});
    final catalog = FakeCatalogRepository(
      spellDetails: {detectMagic.index: detectMagic, shield.index: shield},
    );

    FakeCharactersRepository wizard() => layoutRepo(
      spells: const [
        {'spellIndex': 'detect-magic', 'classIndex': 'wizard'},
        {'spellIndex': 'shield', 'classIndex': 'wizard', 'isPrepared': true},
      ],
      spellcasting: const [
        {
          'classIndex': 'wizard',
          'ability': 'int',
          'saveDc': 13,
          'attackBonus': 5,
          'preparedMax': 3,
        },
      ],
    );

    testWidgets(
      'on the wide PC: two columns, the compact hit point block and the slots side by side',
      (tester) async {
        final repo = wizard();
        await layoutPump(tester, characters: repo, catalog: catalog);
        tester.view.physicalSize = const Size(1400, 1000);
        await tester.pumpAndSettle();
        Rect rect(String key) => tester.getRect(find.byKey(Key(key)));

        final side = rect('combat-side');
        expect(side.right, lessThanOrEqualTo(rect('combat-tabs').left));
        expect(rect('hp-minus').right, lessThan(side.right));
        expect(rect('hp-change-block').width, lessThanOrEqualTo(360));
        expect(
          find.descendant(
            of: find.byKey(const Key('combat-side')),
            matching: find.byKey(const Key('combat-conditions')),
          ),
          findsOneWidget,
        );
        final minus = tester.widget<FilledButton>(find.byKey(const Key('hp-minus')));
        final blood = tester.element(find.byKey(const Key('hp-minus'))).tokens.blood;
        expect(minus.style!.backgroundColor!.resolve({}), blood);

        await openCombatSection(tester, 'spells');
        final level = tester.getRect(find.text('Level 1').first);
        final pips = rect('combat-slot-1-pips');
        final count = rect('combat-slot-1-count');
        expect(pips.left, lessThan(level.right + 40));
        expect(count.left, greaterThan(pips.right));
        expect(count.height, greaterThan(level.height));
        expect(rect('spells-filter').right, lessThan(rect('spells-prepare').left));
        expect(tester.widget(find.byKey(const Key('spells-prepare'))), isA<FilledButton>());

        await layoutTap(tester, 'combat-slot-1-pips');
        expect(repo.slotSpends, hasLength(1));
        await tester.tap(find.byKey(const Key('combat-slot-1-pips')), buttons: kSecondaryButton);
        await tester.pumpAndSettle();
        expect(repo.slotRestores, hasLength(1));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('filters prepared and all, and casts a ritual without spending a slot', (
      tester,
    ) async {
      final repo = wizard();
      await layoutPump(tester, characters: repo, catalog: catalog);
      await openCombatSection(tester, 'spells');
      expect(find.byKey(const Key('combat-slot-1')), findsOneWidget);
      expect(find.byKey(const Key('spells-prepare')), findsOneWidget);
      expect(find.byKey(const Key('combat-spell-shield')), findsOneWidget);
      expect(find.byKey(const Key('combat-spell-detect-magic')), findsNothing);

      await tester.tap(find.byKey(const Key('spells-filter')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('combat-spell-detect-magic')), findsOneWidget);
      expect(find.text('Not prepared · Concentration · Ritual'), findsOneWidget);
      expect(find.byKey(const Key('spell-spend-detect-magic')), findsNothing);

      await layoutTap(tester, 'spell-ritual-detect-magic');
      expect(repo.spellCasts.single.ritual, isTrue);
      expect(repo.slotSpends, isEmpty);
      expect(repo.concentrationCalls, ['detect-magic']);
      expect(
        find.text(
          'Detect Magic cast as a ritual (10 minutes more). Concentrating on Detect Magic.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('"Cast" from the list spends a slot of its level', (tester) async {
      final repo = wizard();
      await layoutPump(tester, characters: repo, catalog: catalog);
      await openCombatSection(tester, 'spells');
      expect(tester.widget<Text>(find.byKey(const Key('spell-cost-shield'))).data, 'Level 1 slot');
      await layoutTap(tester, 'spell-spend-shield');
      expect(repo.spellCasts.single, (
        spellIndex: 'shield',
        classIndex: 'wizard',
        level: 1,
        ritual: false,
      ));
      expect(repo.slotSpends, [(level: 1, amount: 1)]);
      expect(find.text('Level 1 slot spent: Shield.'), findsOneWidget);
    });
  });
}

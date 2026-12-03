import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/l10n/core_localizations.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_core/features/compendium/ui/compendium_page.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';
import 'package:opentrpg_dnd5e/catalog/ui/spell_detail_page.dart';
import 'package:opentrpg_dnd5e/l10n/dnd5e_l10n.dart';

import 'helpers/catalog_fakes.dart';
import 'catalog_fixtures.dart';

void main() {
  group('compendium', () {
    testWidgets('a spell of an expanded list shows the label in the detail and the list', (
      tester,
    ) async {
      const expansion = SpellExpansion(
        subclassIndex: 'pactos-ejemplo-hada',
        subclassName: 'Dama del Bosque de Ejemplo',
        classIndex: 'warlock',
      );
      final repository = FakeCatalogRepository(
        spellDetails: {
          'faerie-fire': const SpellDetail(
            index: 'faerie-fire',
            name: 'Faerie Fire',
            level: 1,
            school: 'Evocation',
            classes: ['Druid'],
            expandedBy: [expansion],
          ),
        },
      );
      await tester.pumpWidget(
        scopeCatalog(
          repository,
          const MaterialApp(
            localizationsDelegates: CoreLocalizations.localizationsDelegates,
            home: SpellDetailPage(index: 'faerie-fire'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('spell-expanded-pactos-ejemplo-hada')), findsOneWidget);
      expect(find.text('Expanded list: Dama del Bosque de Ejemplo (Warlock)'), findsOneWidget);

      final parsed = SpellSummary.fromJson({
        'index': 'faerie-fire',
        'level': 1,
        'school': 'Evocation',
        'expandedBy': [
          {
            'subclassIndex': 'pactos-ejemplo-hada',
            'subclassName': 'Dama del Bosque de Ejemplo',
            'classIndex': 'warlock',
          },
        ],
      });
      expect(
        parsed.expandedBy.single.label(lookupDnd5eLocalizations(const Locale('en'))),
        'Expanded list: Dama del Bosque de Ejemplo',
      );
      expect(SpellSummary.fromJson({'index': 'a', 'level': 1}).expandedBy, isEmpty);

      await pumpCompendiumCatalog(tester, repositoryCatalog(spells: [parsed]));
      expect(
        find.text('Level 1 · Evocation · Expanded list: Dama del Bosque de Ejemplo'),
        findsOneWidget,
      );
    });
    test('SpellSummary, ItemSummary and Subclass read source', () {
      expect(SpellSummary.fromJson({'index': 'a', 'level': 1, 'source': 'p'}).source, 'p');
      expect(SpellDetail.fromJson({'index': 'a', 'level': 1, 'source': 'p'}).source, 'p');
      expect(ItemDetail.fromJson({'id': 'i', 'name': 'X', 'source': 'p'}).source, 'p');
      expect(Subclass.fromJson({'index': 's', 'source': 'p'}).source, 'p');
      expect(RaceDetail.fromJson({'index': 'r', 'source': 'p'}).source, 'p');
      expect(Background.fromJson({'index': 'b', 'source': 'p'}).source, 'p');
      expect(const ItemSummary(id: 'i', name: 'X', source: 'p').isHomebrew, isFalse);
      expect(const ItemSummary(id: 'i', name: 'X', source: 'homebrew').isHomebrew, isTrue);
    });
    testWidgets('the footer shows the attribution', (tester) async {
      await pumpCompendiumCatalog(tester, repositoryCatalog());

      expect(find.byKey(const Key('compendium-attribution')), findsOneWidget);
      expect(find.text(fakeAttributionText), findsOneWidget);
    });
    testWidgets('the dropdowns use the body font and Source takes the full width', (tester) async {
      final theme = AppTheme.dark();
      await tester.pumpWidget(
        scopeCatalog(
          repositoryCatalog(),
          MaterialApp(
            localizationsDelegates: CoreLocalizations.localizationsDelegates,
            theme: theme,
            home: const CompendiumPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final body = theme.textTheme.bodyLarge!.fontFamily;
      expect(body, isNot(theme.textTheme.titleMedium!.fontFamily));
      for (final key in ['compendium-source', 'filter-spell-level', 'filter-spell-class']) {
        final selected = find.descendant(of: find.byKey(Key(key)), matching: find.byType(Text));
        final style = DefaultTextStyle.of(tester.element(selected.first)).style;
        expect(style.fontFamily, body, reason: key);
      }
      final source = tester.getRect(find.byKey(const Key('compendium-source-field')));
      final level = tester.getRect(find.byKey(const Key('filter-spell-level')));
      final klass = tester.getRect(find.byKey(const Key('filter-spell-class')));
      expect(source.left, moreOrLessEquals(level.left));
      expect(source.right, moreOrLessEquals(klass.right));
    });
    testWidgets('the level filter queries the repository with level=3', (tester) async {
      final repository = repositoryCatalog();
      await pumpCompendiumCatalog(tester, repository);
      expect(repository.spellCalls.last.level, isNull);

      await tester.tap(find.byKey(const Key('filter-spell-level')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Level 3').last);
      await tester.pumpAndSettle();

      expect(repository.spellCalls.last.level, 3);
      expect(repository.spellCalls.last.page, 1);
      expect(find.text('Fireball'), findsOneWidget);
      expect(find.text('Magic Missile'), findsNothing);
    });
    testWidgets('the class filter queries with the chosen class', (tester) async {
      final repository = repositoryCatalog();
      await pumpCompendiumCatalog(tester, repository);

      await tester.tap(find.byKey(const Key('filter-spell-class')));
      await tester.pumpAndSettle();
      expect(find.text('Barbarian'), findsNothing);
      await tester.tap(find.text('Wizard').last);
      await tester.pumpAndSettle();

      expect(repository.spellCalls.last.classIndex, 'wizard');
    });
  });
}

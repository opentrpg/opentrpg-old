import 'package:flutter/material.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:opentrpg_core/l10n/core_localizations.dart';
import 'package:opentrpg_core/core/router/app_router.dart';
import 'package:opentrpg_core/features/compendium/ui/compendium_page.dart';
import 'package:opentrpg_dnd5e/catalog/ui/spell_detail_page.dart';
import 'package:opentrpg_dnd5e/dnd5e_routes.dart';

import 'helpers/catalog_fakes.dart';
import 'helpers/fakes.dart';
import 'catalog_fixtures.dart';

void main() {
  group('compendium', () {
    testWidgets('infinite scroll requests the next page', (tester) async {
      final repository = repositoryCatalog(
        spells: [for (var i = 0; i < 120; i++) makeSpell(index: 's$i', name: 'Spell $i')],
      );
      await pumpCompendiumCatalog(tester, repository);
      expect(repository.spellCalls.map((c) => c.page), [1]);
      expect(repository.spellCalls.first.pageSize, 50);

      await tester.scrollUntilVisible(
        find.text('Spell 49'),
        300,
        scrollable: find.descendant(
          of: find.byKey(const Key('spell-list')),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.pumpAndSettle();

      expect(repository.spellCalls.map((c) => c.page), [1, 2]);
    });
    testWidgets('the items tab filters by category', (tester) async {
      final repository = repositoryCatalog();
      await pumpCompendiumCatalog(tester, repository);

      await tester.tap(find.byKey(const Key('tab-items')));
      await tester.pumpAndSettle();
      expect(find.text('Espada larga'), findsOneWidget);
      expect(find.text('Longsword · Weapon · 15 po'), findsOneWidget);

      await tester.tap(find.byKey(const Key('filter-item-category')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Consumables').last);
      await tester.pumpAndSettle();

      expect(repository.itemCalls.last.category, 'Consumable');
      expect(find.text('Potion of Healing'), findsOneWidget);
      expect(find.text('Espada larga'), findsNothing);
    });
    testWidgets('the items tab filters by weapon group', (tester) async {
      final repository = repositoryCatalog();
      repository.itemGroupOf['i1'] = 'martial';
      await pumpCompendiumCatalog(tester, repository);

      await tester.tap(find.byKey(const Key('tab-items')));
      await tester.pumpAndSettle();
      expect(repository.itemGroupCalls.last, isNull);

      await tester.tap(find.byKey(const Key('filter-item-group')));
      await tester.pumpAndSettle();
      expect(find.text('Firearms').last, findsOneWidget);
      await tester.tap(find.text('Martial').last);
      await tester.pumpAndSettle();

      expect(repository.itemGroupCalls.last, 'martial');
      expect(find.text('Espada larga'), findsOneWidget);
      expect(find.text('Potion of Healing'), findsNothing);

      await tester.tap(find.byKey(const Key('filter-item-group')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bombs').last);
      await tester.pumpAndSettle();
      expect(repository.itemGroupCalls.last, 'bomb');
      expect(find.text('No items found.'), findsOneWidget);
    });
    testWidgets('classes, races and conditions are listed and the conditions open a sheet', (
      tester,
    ) async {
      await pumpCompendiumCatalog(tester, repositoryCatalog());

      await tester.tap(find.byKey(const Key('tab-classes')));
      await tester.pumpAndSettle();
      expect(find.text('Mago'), findsOneWidget);
      expect(find.text('Bárbaro'), findsOneWidget);

      await tester.tap(find.byKey(const Key('tab-races')));
      await tester.pumpAndSettle();
      expect(find.text('Elfo'), findsOneWidget);

      await tester.tap(find.byKey(const Key('tab-conditions')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cegado'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('condition-sheet')), findsOneWidget);
      expect(find.text('A blinded creature cannot see.'), findsOneWidget);
    });
    testWidgets('an error shows the message and allows retrying', (tester) async {
      final repository = repositoryCatalog()..error = dioError(null);
      await pumpCompendiumCatalog(tester, repository);

      expect(find.text(networkMessage), findsWidgets);
      expect(find.text('Retry'), findsWidgets);
    });
    testWidgets('tapping a spell opens its detail', (tester) async {
      final router = GoRouter(
        initialLocation: AppRoutes.compendium,
        routes: [
          GoRoute(path: AppRoutes.compendium, builder: (_, _) => const CompendiumPage()),
          GoRoute(
            path: Dnd5eRoutes.spellDetail,
            builder: (_, state) => SpellDetailPage(index: state.pathParameters['index']!),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        scopeCatalog(
          repositoryCatalog(),
          MaterialApp.router(
            localizationsDelegates: CoreLocalizations.localizationsDelegates,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('spell-fireball')));
      await tester.pumpAndSettle();

      expect(find.text('The fire spreads around corners.'), findsOneWidget);
    });
  });
}

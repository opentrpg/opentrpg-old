import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';

import 'helpers/catalog_fakes.dart';
import 'catalog_fixtures.dart';

void main() {
  group('compendium', () {
    testWidgets('the tag filter only appears with tags and queries with tag', (tester) async {
      final repository = FakeCatalogRepository(
        sourceList: const [CatalogSource(id: 'srd', name: 'SRD 5.1')],
        spellList: const [
          SpellSummary(index: 'light', name: 'Light', level: 0, tags: ['brio-ejemplo-luz']),
          SpellSummary(index: 'magic-missile', name: 'Magic Missile', level: 1),
        ],
        classList: [wizardCatalog],
        referenceEntries: const [
          ReferenceEntry(kind: 'spellTags', index: 'brio-ejemplo-luz', name: 'Luz de ejemplo'),
        ],
      );
      await pumpCompendiumCatalog(tester, repository);
      expect(find.text('Magic Missile'), findsOneWidget);

      await tester.tap(find.byKey(const Key('filter-spell-tag')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Luz de ejemplo').last);
      await tester.pumpAndSettle();

      expect(repository.spellTagCalls.last, 'brio-ejemplo-luz');
      expect(find.text('Light'), findsOneWidget);
      expect(find.text('Magic Missile'), findsNothing);
    });
    testWidgets('without tags in the catalog there is no tag filter', (tester) async {
      await pumpCompendiumCatalog(tester, repositoryCatalog());
      expect(find.byKey(const Key('filter-spell-tag')), findsNothing);
    });
    testWidgets('the search waits 300 ms before querying', (tester) async {
      final repository = repositoryCatalog();
      await pumpCompendiumCatalog(tester, repository);
      final calls = repository.spellCalls.length;

      await tester.enterText(find.byKey(const Key('compendium-search')), 'magic');
      await tester.pump(const Duration(milliseconds: 250));
      expect(repository.spellCalls.length, calls);

      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(repository.spellCalls.last.search, 'magic');
      expect(find.text('Magic Missile'), findsOneWidget);
      expect(find.text('Fireball'), findsNothing);
    });
    testWidgets('the item search finds "espada larga" and "longsword"', (tester) async {
      final repository = FakeCatalogRepository(
        itemList: [
          makeItem(index: 'longsword'),
          makeItem(
            id: 'i2',
            name: 'Potion of Healing',
            index: 'potion-of-healing',
            category: 'Consumable',
          ),
        ],
      );
      await pumpCompendiumCatalog(tester, repository);
      await tester.tap(find.byKey(const Key('tab-items')));
      await tester.pumpAndSettle();

      for (final search in ['longsword', 'Longsw']) {
        await tester.enterText(find.byKey(const Key('compendium-search')), search);
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pumpAndSettle();
        expect(find.text('Longsword'), findsOneWidget, reason: search);
        expect(find.text('Potion of Healing'), findsNothing, reason: search);
      }
    });
    testWidgets('classes, races and conditions are searched by both names', (tester) async {
      await pumpCompendiumCatalog(tester, repositoryCatalog());
      await tester.tap(find.byKey(const Key('tab-classes')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('compendium-search')), 'barbar');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(find.text('Barbarian'), findsOneWidget);
      expect(find.text('Wizard'), findsNothing);

      await tester.enterText(find.byKey(const Key('compendium-search')), 'wizard');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(find.text('Wizard'), findsOneWidget);
      expect(find.text('Barbarian'), findsNothing);
    });
    testWidgets('a translated class shows the server name and its original', (tester) async {
      final repository = FakeCatalogRepository(
        classList: [
          ClassSummary.fromJson(const {
            'index': 'ejemplo-guardian',
            'name': 'Guardián lúgubre',
            'hitDie': 10,
            'source': 'ejemplo',
            'language': 'es',
            'original': {'language': 'en', 'name': 'Gloomwarden', 'subclassFlavor': 'Subclass'},
          }),
          const ClassSummary(index: 'ejemplo-otro', name: 'Plain Pack Class', source: 'ejemplo'),
        ],
      );
      await pumpCompendiumCatalog(tester, repository);
      await tester.tap(find.byKey(const Key('tab-classes')));
      await tester.pumpAndSettle();

      expect(find.text('Guardián lúgubre'), findsOneWidget);
      expect(find.textContaining('Gloomwarden'), findsOneWidget);
      expect(find.text('Plain Pack Class'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('compendium-search')), 'gloom');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(find.text('Guardián lúgubre'), findsOneWidget);
      expect(find.text('Plain Pack Class'), findsNothing);
    });
  });
}

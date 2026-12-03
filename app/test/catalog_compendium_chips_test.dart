import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/l10n/core_localizations.dart';
import 'package:opentrpg_core/core/ui/source_chip.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';
import 'package:opentrpg_dnd5e/catalog/ui/spell_detail_page.dart';

import 'helpers/catalog_fakes.dart';
import 'catalog_fixtures.dart';

void main() {
  group('compendium', () {
    testWidgets('the spell list shows the results', (tester) async {
      await pumpCompendiumCatalog(tester, repositoryCatalog());

      expect(find.text('Fireball'), findsOneWidget);
      expect(find.text('Magic Missile'), findsOneWidget);
      expect(find.text('Level 3 · Evocation'), findsOneWidget);
      expect(find.text('Cantrip · Evocation'), findsOneWidget);
    });
    testWidgets('a pack spell shows the chip with the pack name', (tester) async {
      final repository = repositoryCatalog(
        spells: [
          makeSpell(),
          makeSpell(
            index: 'rayo-ejemplo',
            name: 'Rayo de Ejemplo',
            level: 1,
            source: 'reinos-ejemplo',
          ),
          makeSpell(index: 'light', name: 'Light', level: 0, source: 'homebrew'),
        ],
        sources: const [
          CatalogSource(id: 'srd', name: 'SRD 5.1'),
          CatalogSource(id: 'reinos-ejemplo', name: 'Reinos de Ejemplo', version: '1.0'),
        ],
      );
      await pumpCompendiumCatalog(tester, repository);

      expect(find.text('Reinos de Ejemplo'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('spell-rayo-ejemplo')),
          matching: find.byKey(const Key('source-chip-reinos-ejemplo')),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('spell-fireball')),
          matching: find.byType(SourceChip),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('source-chip-srd')), findsNothing);
      expect(find.text('Campaign'), findsOneWidget);
    });
    testWidgets('when the pack is not among the sources the chip shows its id', (tester) async {
      final repository = repositoryCatalog(
        spells: [
          makeSpell(index: 'rayo-ejemplo', name: 'Rayo de Ejemplo', source: 'reinos-ejemplo'),
        ],
      );
      await pumpCompendiumCatalog(tester, repository);

      expect(find.text('reinos-ejemplo'), findsOneWidget);
    });
    testWidgets('the detail of a pack spell shows the chip', (tester) async {
      final repository = FakeCatalogRepository(
        spellDetails: {
          'rayo-ejemplo': const SpellDetail(
            index: 'rayo-ejemplo',
            name: 'Rayo de Ejemplo',
            level: 1,
            source: 'reinos-ejemplo',
          ),
        },
        sourceList: const [
          CatalogSource(id: 'srd', name: 'SRD 5.1'),
          CatalogSource(id: 'reinos-ejemplo', name: 'Reinos de Ejemplo'),
        ],
      );
      await tester.pumpWidget(
        scopeCatalog(
          repository,
          const MaterialApp(
            localizationsDelegates: CoreLocalizations.localizationsDelegates,
            home: SpellDetailPage(index: 'rayo-ejemplo'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Reinos de Ejemplo'), findsOneWidget);
    });
  });
}

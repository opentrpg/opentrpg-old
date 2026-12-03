import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/catalog/content_original.dart';
import 'package:opentrpg_dnd5e/catalog/data/beast_models.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';

import 'helpers/catalog_fakes.dart';
import 'catalog_fixtures.dart';

const _gloomhound = BeastSummary(index: 'gloomhound', name: 'Gloomhound');
const _emberfox = BeastSummary(index: 'emberfox', name: 'Emberfox');
const _driftRule = RuleSummary(index: 'drift', title: 'Drift Rules', category: 'variant');
const _hazeRule = RuleSummary(index: 'haze', title: 'Haze Rules', category: 'variant');

class _ServerSearchCatalog extends FakeCatalogRepository {
  _ServerSearchCatalog({super.rollTableList});

  final List<String?> creatureSearches = [];
  final List<({String? search, String? category})> ruleSearches = [];

  @override
  Future<List<BeastSummary>> creatures({
    double? maxCr,
    bool? fly,
    bool? swim,
    String? search,
    String? type,
    bool? companionOnly,
    String? campaignId,
  }) async {
    creatureSearches.add(search);
    return search == null ? const [_gloomhound, _emberfox] : const [_gloomhound];
  }

  @override
  Future<List<RuleSummary>> rules({String? search, String? category, String? campaignId}) async {
    ruleSearches.add((search: search, category: category));
    return search == null ? const [_driftRule, _hazeRule] : const [_driftRule];
  }
}

Future<void> _search(WidgetTester tester, String text) async {
  await tester.enterText(find.byKey(const Key('compendium-search')), text);
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pumpAndSettle();
}

Future<void> _openTab(WidgetTester tester, String id) async {
  final tab = find.byKey(Key('tab-$id'));
  await tester.ensureVisible(tab);
  await tester.pumpAndSettle();
  await tester.tap(tab);
  await tester.pumpAndSettle();
}

void main() {
  group('compendium server search', () {
    testWidgets('the creatures tab shows what the server matched in any language', (tester) async {
      final repository = _ServerSearchCatalog();
      await pumpCompendiumCatalog(tester, repository);
      await _openTab(tester, 'beasts');
      expect(find.text('Gloomhound'), findsOneWidget);
      expect(find.text('Emberfox'), findsOneWidget);

      await _search(tester, 'sabueso sombrío');
      expect(repository.creatureSearches.last, 'sabueso sombrío');
      expect(find.text('Gloomhound'), findsOneWidget);
      expect(find.text('Emberfox'), findsNothing);

      await _search(tester, '');
      expect(find.text('Emberfox'), findsOneWidget);
    });

    testWidgets('the rules tab shows what the server matched, body included', (tester) async {
      final repository = _ServerSearchCatalog();
      await pumpCompendiumCatalog(tester, repository);
      await _openTab(tester, 'rules');
      expect(find.byKey(const Key('rule-haze')), findsOneWidget);

      await _search(tester, 'niebla espesa');
      expect(repository.ruleSearches.last, (search: 'niebla espesa', category: null));
      expect(find.byKey(const Key('rule-drift')), findsOneWidget);
      expect(find.byKey(const Key('rule-haze')), findsNothing);
    });

    testWidgets('the roll tables tab also matches the original name', (tester) async {
      await pumpCompendiumCatalog(
        tester,
        _ServerSearchCatalog(
          rollTableList: const [
            RollTable(
              key: 'tabla-bruma',
              name: 'Tabla de bruma',
              dice: 'd6',
              original: ContentOriginal(language: 'en', fields: {'name': 'Mist Table'}),
            ),
            RollTable(key: 'tabla-ceniza', name: 'Tabla de ceniza', dice: 'd6'),
          ],
        ),
      );
      await _openTab(tester, 'tables');
      await _search(tester, 'mist');
      expect(find.byKey(const Key('roll-table-tabla-bruma')), findsOneWidget);
      expect(find.byKey(const Key('roll-table-tabla-ceniza')), findsNothing);
    });
  });
}

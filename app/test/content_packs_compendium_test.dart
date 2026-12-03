import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';

import 'content_packs_catalog_fixtures.dart';
import 'content_packs_fixtures.dart';
import 'helpers/app_pump.dart';
import 'helpers/catalog_fakes.dart';

Future<void> _pickSource(WidgetTester tester, String id) async {
  await tapByKey(tester, 'compendium-source');
  await tester.tap(find.byKey(Key('compendium-source-$id')).last);
  await tester.pumpAndSettle();
}

void main() {
  group('compendium browsing', () {
    testWidgets('the source selector leaves only the pack content', (tester) async {
      await pumpPackApp(tester, location: '/compendium');
      await openCompendiumTab(tester, 'classes');

      expect(find.byKey(const Key('class-fighter')), findsOneWidget);
      expect(find.byKey(Key('class-${alchemistSummary.index}')), findsOneWidget);
      expect(find.byKey(const Key('source-chip-$examplePackId')), findsOneWidget);
      expect(find.byKey(const Key('compendium-campaign-only')), findsNothing);

      await _pickSource(tester, examplePackId);
      expect(find.byKey(const Key('class-fighter')), findsNothing);
      expect(find.byKey(Key('class-${alchemistSummary.index}')), findsOneWidget);

      await openCompendiumTab(tester, 'conditions');
      expect(find.byKey(const Key('condition-blinded')), findsNothing);
      expect(find.byKey(const Key('condition-reinos-ejemplo-oxidado')), findsOneWidget);

      await _pickSource(tester, 'srd');
      expect(find.byKey(const Key('condition-blinded')), findsOneWidget);
      expect(find.byKey(const Key('condition-reinos-ejemplo-oxidado')), findsNothing);

      await _pickSource(tester, 'all');
      expect(find.byKey(const Key('condition-blinded')), findsOneWidget);
      expect(find.byKey(const Key('condition-reinos-ejemplo-oxidado')), findsOneWidget);
    });

    testWidgets('from the campaign it shows only what is active, unless the filter is removed', (
      tester,
    ) async {
      final (packs: _, :catalog, :router) = await pumpPackApp(
        tester,
        location: '/campaigns/c1/general/settings',
      );
      await tapByKey(tester, 'campaign-packs-compendium');
      expect(router.state.uri.path, '/campaigns/c1/compendium');

      await openCompendiumTab(tester, 'classes');
      final chip = find.byKey(const Key('compendium-campaign-only'));
      expect(tester.widget<FilterChip>(chip).selected, isTrue);
      expect(catalog.campaignCalls, contains('c1'));
      expect(find.byKey(const Key('class-fighter')), findsOneWidget);
      expect(find.byKey(Key('class-${alchemistSummary.index}')), findsNothing);

      await tapByKey(tester, 'compendium-source');
      expect(find.byKey(const Key('compendium-source-$examplePackId')), findsNothing);
      await tester.tap(find.byKey(const Key('compendium-source-all')).last);
      await tester.pumpAndSettle();

      await tapAndSettle(tester, chip);
      expect(tester.widget<FilterChip>(chip).selected, isFalse);
      expect(find.byKey(Key('class-${alchemistSummary.index}')), findsOneWidget);
    });

    testWidgets('the Rules tab searches and opens the rule text', (tester) async {
      await pumpPackApp(tester, location: '/compendium');
      await openCompendiumTab(tester, 'rules');

      expect(find.byKey(Key('rule-${firearmsRule.index}')), findsOneWidget);
      expect(find.byKey(Key('rule-${variantRule.index}')), findsOneWidget);
      expect(find.text('Equipment · pólvora'), findsOneWidget);

      await tapByKey(tester, 'filter-rule-category');
      await tester.tap(find.text('Variant').last);
      await tester.pumpAndSettle();
      expect(find.byKey(Key('rule-${firearmsRule.index}')), findsNothing);
      expect(find.byKey(Key('rule-${variantRule.index}')), findsOneWidget);
      await tapByKey(tester, 'filter-rule-category');
      await tester.tap(find.text('All').last);
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('compendium-search')), 'fuego');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(find.byKey(Key('rule-${variantRule.index}')), findsNothing);

      await tapByKey(tester, 'rule-${firearmsRule.index}');
      expect(find.text('Armas de fuego de ejemplo'), findsWidgets);
      expect(find.byKey(const Key('rule-body')), findsOneWidget);
      expect(find.textContaining('Recargarla es una acción.'), findsOneWidget);
      expect(find.byKey(const Key('source-chip-$examplePackId')), findsOneWidget);
    });

    testWidgets('without packs, the Rules tab explains it', (tester) async {
      await pumpRealApp(
        tester,
        location: '/compendium',
        fakes: AppFakes(catalog: FakeCatalogRepository()),
      );
      await openCompendiumTab(tester, 'rules');

      expect(find.text('There are no rules. They arrive with content packs.'), findsOneWidget);
    });
  });
}

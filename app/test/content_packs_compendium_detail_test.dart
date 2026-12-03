import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';

import 'content_packs_catalog_fixtures.dart';
import 'content_packs_fixtures.dart';

void main() {
  group('compendium details', () {
    testWidgets('the detail of a new class uses the level table and its resources', (tester) async {
      await pumpPackApp(tester, location: '/compendium/classes/${alchemistSummary.index}');

      expect(find.text('Una erudita que mezcla reactivos en plena batalla.'), findsOneWidget);
      expect(find.byKey(const Key('source-chip-$examplePackId')), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('catalog-provenance'))).data,
        'Crónicas del Faro · 2 · p. 12',
      );
      expect(find.textContaining('Chosen at level 3', findRichText: true), findsOneWidget);
      expect(find.byKey(const Key('class-level-table')), findsOneWidget);
      expect(find.byKey(const Key('resource-1-bombs')), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const Key('resource-2-bombs'))).data, '3');
      expect(find.byKey(const Key('resource-1-tonic')), findsNothing);
      expect(find.byKey(const Key('slot-2-1')), findsOneWidget);

      final spellcasting = find.byKey(const Key('class-spellcasting'));
      await tester.ensureVisible(spellcasting);
      expect(find.textContaining('Own table', findRichText: true), findsOneWidget);
      expect(find.textContaining('Prepared', findRichText: true), findsOneWidget);

      final resources = find.byKey(const Key('class-resource-tonic'));
      await tester.ensureVisible(resources);
      expect(find.text('Maximum: Intelligence mod. · Recovers: Short rest'), findsOneWidget);
      expect(
        find.text('Maximum according to the level table · Recovers: Long rest'),
        findsOneWidget,
      );

      await tester.ensureVisible(find.byKey(const Key('class-multiclassing')));
      expect(find.textContaining('Intelligence 13', findRichText: true), findsOneWidget);
      expect(find.textContaining('1 skill', findRichText: true), findsOneWidget);
    });

    testWidgets('a detail without provenance shows no provenance line', (tester) async {
      await pumpPackApp(tester, location: '/compendium/classes/fighter');

      expect(find.byKey(const Key('catalog-provenance')), findsNothing);
    });

    testWidgets('pack creatures appear in Beasts with their full sheet', (tester) async {
      await pumpPackApp(tester, location: '/compendium');
      await openCompendiumTab(tester, 'beasts');

      expect(find.byKey(const Key('beast-wolf')), findsOneWidget);
      expect(find.byKey(Key('beast-${golemBeast.index}')), findsOneWidget);
      expect(find.textContaining('construct · CR 5'), findsOneWidget);

      await tapByKey(tester, 'beast-${golemBeast.index}');
      expect(
        tester.widget<Text>(find.byKey(const Key('beast-type'))).data,
        'Large · construct (ejemplo)',
      );
      expect(find.text('REACTIONS'), findsOneWidget);
      expect(find.text('LEGENDARY ACTIONS'), findsOneWidget);
      expect(find.byKey(const Key('beast-action-1')), findsOneWidget);
      expect(find.byKey(const Key('beast-action-2')), findsOneWidget);
      expect(find.textContaining('SRD 5.1 content'), findsNothing);
    });

    testWidgets('a firearm detail shows reload, misfire and its properties', (tester) async {
      await pumpPackApp(tester, location: '/compendium/items/pistol');

      expect(find.textContaining('4 shots', findRichText: true), findsOneWidget);
      expect(find.textContaining('1–2 on the d20', findRichText: true), findsOneWidget);
      expect(find.textContaining('Hace mucho ruido.', findRichText: true), findsOneWidget);
      expect(find.byKey(const Key('item-property-reinos-ejemplo-misfire')), findsOneWidget);
    });
  });
}

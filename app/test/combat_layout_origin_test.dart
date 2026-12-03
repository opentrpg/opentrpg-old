import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';
import 'package:opentrpg_dnd5e/catalog/ui/feature_detail_page.dart';
import 'package:opentrpg_dnd5e/catalog/ui/race_detail_page.dart';
import 'package:opentrpg_dnd5e/catalog/ui/spell_detail_page.dart';

import 'helpers/catalog_fakes.dart';
import 'helpers/character_fakes.dart';
import 'helpers/combat_tabs.dart';

import 'combat_layout_fixtures.dart';

void main() {
  group('origin of the resources', () {
    final catalog = FakeCatalogRepository(
      featureDetails: const {
        'ejemplo-rasgo': Feature(
          index: 'ejemplo-rasgo',
          name: 'Rasgo de ejemplo',
          classIndex: 'fighter',
          level: 1,
          description: ['Texto ficticio del rasgo.'],
        ),
      },
      spellDetails: {
        'shield': SpellDetail.fromJson(const {'index': 'shield', 'name': 'Shield', 'level': 1}),
      },
      raceDetails: const {'human': RaceDetail(index: 'human', name: 'Human')},
    );

    FakeCharactersRepository repo() => layoutRepo(
      combat: makeCombatJson(
        resources: [
          layoutResource(
            'f1',
            'Rasgo de ejemplo',
            sourceKind: 'feature',
            sourceIndex: 'ejemplo-rasgo',
          ),
          layoutResource(
            's1',
            'Shield',
            key: 'race.shield',
            sourceKind: 'spell',
            sourceIndex: 'shield',
          ),
          layoutResource(
            'o1',
            'Opción de ejemplo',
            sourceKind: 'option',
            sourceIndex: 'ejemplo-opcion',
            sourceDescription: 'Primer párrafo ficticio.\n\nSegundo párrafo ficticio.',
          ),
          layoutResource(
            't1',
            'Rasgo racial de ejemplo (raza)',
            sourceKind: 'trait',
            sourceIndex: 'ejemplo',
            sourceDescription: 'Texto ficticio del rasgo racial.',
          ),
          layoutResource(
            't2',
            'Rasgo de subraza (subraza)',
            sourceKind: 'trait',
            sourceIndex: 'sub',
          ),
          layoutResource('m1', 'Recurso manual'),
        ],
      ),
    );

    testWidgets('a class feature opens its detail', (tester) async {
      await layoutPump(tester, characters: repo(), catalog: catalog);
      await openCombatSection(tester, 'resources');
      await layoutTap(tester, 'resource-f1-info');
      expect(find.byType(FeatureDetailPage), findsOneWidget);
      expect(find.textContaining('Texto ficticio del rasgo.'), findsOneWidget);
    });

    testWidgets('a spell with uses opens the spell', (tester) async {
      await layoutPump(tester, characters: repo(), catalog: catalog);
      await openCombatSection(tester, 'resources');
      await layoutTap(tester, 'resource-s1-info');
      expect(find.byType(SpellDetailPage), findsOneWidget);
    });

    testWidgets('an option or a feat shows its description in a sheet', (tester) async {
      await layoutPump(tester, characters: repo(), catalog: catalog);
      await openCombatSection(tester, 'resources');
      await layoutTap(tester, 'resource-o1-info');
      final sheet = find.byKey(const Key('rules-text-sheet'));
      expect(sheet, findsOneWidget);
      expect(find.descendant(of: sheet, matching: find.text('Opción de ejemplo')), findsOneWidget);
      expect(find.text('Primer párrafo ficticio.'), findsOneWidget);
      expect(find.text('Segundo párrafo ficticio.'), findsOneWidget);
    });

    testWidgets(
      'a racial trait opens the trait itself, not the race; without an origin there is no button',
      (tester) async {
        await layoutPump(tester, characters: repo(), catalog: catalog);
        await openCombatSection(tester, 'resources');
        expect(find.byKey(const Key('resource-m1-info')), findsNothing);

        await layoutTap(tester, 'resource-t1-info');
        expect(find.byType(RaceDetailPage), findsNothing);
        final sheet = find.byKey(const Key('rules-text-sheet'));
        expect(sheet, findsOneWidget);
        expect(
          find.descendant(of: sheet, matching: find.text('Rasgo racial de ejemplo')),
          findsOneWidget,
        );
        expect(find.text('Texto ficticio del rasgo racial.'), findsOneWidget);
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();
        expect(sheet, findsNothing);

        await layoutTap(tester, 'resource-t2-info');
        expect(find.descendant(of: sheet, matching: find.text('Rasgo de subraza')), findsOneWidget);
        expect(find.text('No description.'), findsOneWidget);
      },
    );
  });
}

import 'package:flutter/material.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';

import 'content_packs_fixtures.dart';
import 'helpers/app_pump.dart';
import 'helpers/catalog_fakes.dart';

void main() {
  group('auxiliary levels', () {
    const veil = ClassSummary(
      index: 'reinos-ejemplo-velo',
      name: 'Velo de ejemplo',
      hitDie: 6,
      source: examplePackId,
      auxiliary: true,
    );

    testWidgets('they are not offered on creation and their sheet explains the requirements', (
      tester,
    ) async {
      final catalog = FakeCatalogRepository(
        classList: const [fighterSummary, veil],
        raceList: const [humanSummary],
        raceDetails: const {
          'human': RaceDetail(index: 'human', name: 'Human', speed: 30, languages: ['Common']),
        },
        classDetails: {
          veil.index: const ClassDetail(
            index: 'reinos-ejemplo-velo',
            name: 'Velo de ejemplo',
            hitDie: 6,
            source: examplePackId,
            auxiliary: true,
            prerequisitesText: 'Nivel de personaje 3.',
            countsAsCasterLevel: true,
            levels: [ClassLevel(level: 1)],
          ),
        },
        sourceList: catalogSources,
      );
      final router = await pumpRealApp(
        tester,
        location: '/campaigns/c1/characters/new',
        fakes: AppFakes(catalog: catalog),
      );
      await tester.enterText(find.byKey(const Key('wizard-name')), 'Merlina');
      await tester.pumpAndSettle();
      await tapByKey(tester, 'wizard-next');
      await tapByKey(tester, 'race-human');
      await tapByKey(tester, 'wizard-next');
      expect(find.byKey(const Key('class-fighter')), findsOneWidget);
      expect(find.byKey(Key('class-${veil.index}')), findsNothing);

      router.go('/compendium/classes/${veil.index}');
      await tester.pumpAndSettle();
      expect(
        find.text('Tipo: Nivel auxiliar (se toma una sola vez, después del nivel 1)'),
        findsOneWidget,
      );
      expect(find.text('Requisitos: Nivel de personaje 3.'), findsOneWidget);
      expect(
        find.text('Lanzamiento: Cuenta como un nivel más de tu clase lanzadora'),
        findsOneWidget,
      );
    });
  });

  group('spellcasting without slots', () {
    testWidgets('the class shows its HP cost and the spell shows who it is a ritual for', (
      tester,
    ) async {
      const penitent = ClassDetail(
        index: 'reinos-ejemplo-penitente',
        name: 'Penitente de ejemplo',
        hitDie: 8,
        isSpellcaster: true,
        spellcastingAbility: 'wis',
        source: examplePackId,
        spellcasting: ClassSpellcasting(
          progression: 'hitPoints',
          preparation: 'known',
          maxSpellLevel: {1: 1, 5: 2},
          hitPointCost: [2, 4],
          usesResource: 'reinos-ejemplo-plegarias',
        ),
        levels: [ClassLevel(level: 1)],
      );
      final catalog = FakeCatalogRepository(
        classList: const [
          ClassSummary(index: 'reinos-ejemplo-escriba', name: 'Escriba de ejemplo', hitDie: 6),
        ],
        classDetails: {penitent.index: penitent},
        spellDetails: const {
          'alarm': SpellDetail(
            index: 'alarm',
            name: 'Alarm',
            level: 1,
            ritualForClasses: ['reinos-ejemplo-escriba'],
          ),
        },
        sourceList: catalogSources,
      );
      final router = await pumpRealApp(
        tester,
        location: '/compendium/classes/${penitent.index}',
        fakes: AppFakes(catalog: catalog),
      );

      expect(find.text('Progresión: Sin espacios: cuesta puntos de golpe'), findsOneWidget);
      expect(
        find.text('Nivel máximo de conjuro: nivel 1 desde el nivel 1, nivel 2 desde el nivel 5'),
        findsOneWidget,
      );
      expect(find.text('Coste en PG: 1.º: 2, 2.º: 4'), findsOneWidget);

      router.go('/compendium/spells/alarm');
      await tester.pumpAndSettle();
      expect(find.text('Ritual: Solo para Escriba de ejemplo'), findsOneWidget);
    });

    test('ClassSpellcasting and Spellcasting read the slotless fields', () {
      final info = ClassSpellcasting.fromJson({
        'progression': 'ritualsOnly',
        'preparation': 'known',
        'ritual': true,
        'maxSpellLevel': {'1': 1, '9': 3},
        'treatAsRitual': ['alarm'],
      });
      expect(info.maxSpellLevel, {1: 1, 9: 3});
      expect(info.treatAsRitual, ['alarm']);
      expect(info.hitPointCost, isEmpty);
    });
  });
}

import 'package:flutter/material.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';

import 'content_packs_catalog_fixtures.dart';
import 'content_packs_fixtures.dart';

void main() {
  group('compendium details', () {
    testWidgets('the detail of a new class uses the level table and its resources', (tester) async {
      await pumpPackApp(tester, location: '/compendium/classes/${alchemistSummary.index}');

      expect(find.text('Una erudita que mezcla reactivos en plena batalla.'), findsOneWidget);
      expect(find.byKey(const Key('source-chip-$examplePackId')), findsOneWidget);
      expect(find.textContaining('Se elige a nivel 3', findRichText: true), findsOneWidget);
      expect(find.byKey(const Key('class-level-table')), findsOneWidget);
      expect(find.byKey(const Key('resource-1-bombs')), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const Key('resource-2-bombs'))).data, '3');
      expect(find.byKey(const Key('resource-1-tonic')), findsNothing);
      expect(find.byKey(const Key('slot-2-1')), findsOneWidget);

      final spellcasting = find.byKey(const Key('class-spellcasting'));
      await tester.ensureVisible(spellcasting);
      expect(find.textContaining('Tabla propia', findRichText: true), findsOneWidget);
      expect(find.textContaining('Preparados', findRichText: true), findsOneWidget);

      final resources = find.byKey(const Key('class-resource-tonic'));
      await tester.ensureVisible(resources);
      expect(
        find.text('Máximo: Mod. de Inteligencia · Se recupera: Descanso corto'),
        findsOneWidget,
      );
      expect(
        find.text('Máximo según la tabla de niveles · Se recupera: Descanso largo'),
        findsOneWidget,
      );

      await tester.ensureVisible(find.byKey(const Key('class-multiclassing')));
      expect(find.textContaining('Inteligencia 13', findRichText: true), findsOneWidget);
      expect(find.textContaining('1 habilidad', findRichText: true), findsOneWidget);
    });

    testWidgets('pack creatures appear in Beasts with their full sheet', (tester) async {
      await pumpPackApp(tester, location: '/compendium');
      await openCompendiumTab(tester, 'beasts');

      expect(find.byKey(const Key('beast-wolf')), findsOneWidget);
      expect(find.byKey(Key('beast-${golemBeast.index}')), findsOneWidget);
      expect(find.textContaining('constructo · VD 5'), findsOneWidget);

      await tapByKey(tester, 'beast-${golemBeast.index}');
      expect(
        tester.widget<Text>(find.byKey(const Key('beast-type'))).data,
        'Grande · constructo (ejemplo)',
      );
      expect(find.text('Reacciones'), findsOneWidget);
      expect(find.text('Acciones legendarias'), findsOneWidget);
      expect(find.byKey(const Key('beast-action-1')), findsOneWidget);
      expect(find.byKey(const Key('beast-action-2')), findsOneWidget);
      expect(find.textContaining('Contenido del SRD 5.1'), findsNothing);
    });

    testWidgets('a firearm detail shows reload, misfire and its properties', (tester) async {
      await pumpPackApp(tester, location: '/compendium/items/pistol');

      expect(find.textContaining('4 disparos', findRichText: true), findsOneWidget);
      expect(find.textContaining('1–2 en el d20', findRichText: true), findsOneWidget);
      expect(find.textContaining('Hace mucho ruido.', findRichText: true), findsOneWidget);
      expect(find.byKey(const Key('item-property-reinos-ejemplo-misfire')), findsOneWidget);
    });
  });
}

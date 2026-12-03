import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/ui/selection_grid.dart';

import 'package:opentrpg_dnd5e/catalog/ui/table_entry_tags.dart';
import 'package:opentrpg_dnd5e/i18n/glossary.dart';
import 'package:opentrpg_dnd5e/l10n/dnd5e_localizations.dart';

import 'personality_roll_tables_fixtures.dart';

void main() {
  group('personality step', () {
    testWidgets('the tables are named by the background in the device language', (tester) async {
      debugGlossaryLanguageOverride = 'es';
      addTearDown(() => debugGlossaryLanguageOverride = null);
      await toPersonalityPersonalityRollTables(tester, 'Acólito');
      expect(find.textContaining('tables of Acólito'), findsOneWidget);
    });

    testWidgets('rolling, choosing and writing travel in the sheet patch', (tester) async {
      final characters = await toPersonalityPersonalityRollTables(tester, 'Cartógrafo de ejemplo');
      expect(find.text('Roll d3'), findsOneWidget);
      expect(find.text('Roll d2'), findsNWidgets(4));
      expect(find.text('Lawful'), findsOneWidget);
      expect(find.text('Any'), findsOneWidget);
      expect(find.byKey(const Key('personality-ideal-0-tag-alignment')), findsOneWidget);
      expect(find.byKey(const Key('personality-table-specialty-1-tag-zona')), findsOneWidget);
      expect(find.text('Subsuelo'), findsOneWidget);

      await tapKeyPersonalityRollTables(tester, 'personality-roll-traits');
      expect(
        fieldPersonalityRollTables(tester, 'personality-text-traits-0'),
        traitsPersonalityRollTables[0],
      );
      expect(
        fieldPersonalityRollTables(tester, 'personality-text-traits-1'),
        traitsPersonalityRollTables[1],
      );
      expect(tilePersonalityRollTables(tester, 'personality-traits-0'), SelectionState.selected);
      expect(tilePersonalityRollTables(tester, 'personality-traits-2'), SelectionState.blocked);

      await tapKeyPersonalityRollTables(tester, 'personality-traits-0');
      await tapKeyPersonalityRollTables(tester, 'personality-traits-2');
      expect(
        fieldPersonalityRollTables(tester, 'personality-text-traits-0'),
        traitsPersonalityRollTables[2],
      );

      await tapKeyPersonalityRollTables(tester, 'personality-ideal-1');
      expect(
        fieldPersonalityRollTables(tester, 'personality-text-ideal-0'),
        idealsPersonalityRollTables[1].text,
      );
      await tapKeyPersonalityRollTables(tester, 'personality-roll-bond');
      expect(
        fieldPersonalityRollTables(tester, 'personality-text-bond-0'),
        bondsPersonalityRollTables[0],
      );
      await tester.enterText(
        find.byKey(const Key('personality-text-flaw-0')),
        'Mi defecto escrito a mano.',
      );
      await tester.pumpAndSettle();
      expect(tilePersonalityRollTables(tester, 'personality-flaw-0'), SelectionState.available);
      await tapKeyPersonalityRollTables(tester, 'personality-table-specialty-1');
      expect(fieldPersonalityRollTables(tester, 'personality-text-detail'), 'Especialidad: Cuevas');
      expect(find.byKey(const Key('personality-warning')), findsNothing);

      await submitPersonalityRollTables(tester);
      final patch = characters.patches.last;
      expect(
        patch.personalityTraits,
        '${traitsPersonalityRollTables[2]}\n${traitsPersonalityRollTables[1]}',
      );
      expect(patch.ideals, idealsPersonalityRollTables[1].text);
      expect(patch.bonds, bondsPersonalityRollTables[0]);
      expect(patch.flaws, 'Mi defecto escrito a mano.');
      expect(patch.backgroundDetail, 'Especialidad: Cuevas');
      expect(
        patch.toJson()['personalityTraits'],
        '${traitsPersonalityRollTables[2]}\n${traitsPersonalityRollTables[1]}',
      );
    });
    testWidgets('the background detail shows the entry tags as chips', (tester) async {
      await toBackgroundPersonalityRollTables(tester, 'Cartógrafo de ejemplo');
      await tapKeyPersonalityRollTables(tester, 'detail-background-pack-cartografo');
      expect(find.byKey(const Key('background-detail-pack-cartografo')), findsOneWidget);
      expect(find.text('1. Ideal ficticio uno.'), findsOneWidget);
      expect(find.byKey(const Key('background-ideals-0-tag-alignment')), findsOneWidget);
      expect(find.text('Lawful'), findsOneWidget);
      expect(find.byKey(const Key('background-table-specialty-1-tag-zona')), findsOneWidget);
      expect(find.text('Subsuelo'), findsOneWidget);
      expect(find.byKey(const Key('background-traits-0-tag-alignment')), findsNothing);
    });
    testWidgets('an alignment tag "Any" is shown with its translated label', (tester) async {
      await toPersonalityPersonalityRollTables(tester, 'Cartógrafo de ejemplo');
      expect(
        find.descendant(
          of: find.byKey(const Key('personality-ideal-1-tag-alignment')),
          matching: find.text('Any'),
        ),
        findsOneWidget,
      );
      final es = lookupDnd5eLocalizations(const Locale('es'));
      expect(tableEntryTagLabel(es, 'alignment', 'Any'), es.characterFormatIdealAny);
      expect(tableEntryTagLabel(es, 'alignment', 'Any'), isNot('Any'));
      expect(tableEntryTagLabel(es, 'zona', 'Any'), 'Any');
    });

    testWidgets('an entry without tags shows no tag chips', (tester) async {
      await toPersonalityPersonalityRollTables(tester, 'Cartógrafo de ejemplo');
      expect(find.byType(TableEntryTags), findsNWidgets(3));
      for (final key in [
        'personality-traits-0',
        'personality-bond-0',
        'personality-table-specialty-0',
      ]) {
        expect(
          find.byWidgetPredicate(
            (w) =>
                w.key is ValueKey<String> &&
                (w.key! as ValueKey<String>).value.startsWith('$key-tag'),
          ),
          findsNothing,
          reason: key,
        );
      }
    });

    testWidgets('without tables it only asks for text and "Siguiente" warns without blocking', (
      tester,
    ) async {
      final characters = await toPersonalityPersonalityRollTables(tester, 'Trasfondo sin tablas');
      expect(find.textContaining('Roll d'), findsNothing);
      expect(find.byType(SelectionTile), findsNothing);
      expect(find.byKey(const Key('personality-text-detail')), findsNothing);

      await tester.enterText(find.byKey(const Key('personality-text-traits-0')), 'Rasgo propio.');
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Incomplete personality: one trait, the ideal, the bond and the flaw missing. '
          'You can complete it later on the sheet.',
        ),
        findsOneWidget,
      );

      await nextPersonalityRollTables(tester);
      expect(find.byKey(const Key('personality-next-warning')), findsOneWidget);
      expect(find.byKey(const Key('step-equipment')), findsOneWidget);

      await submitPersonalityRollTables(tester);
      final patch = characters.patches.last;
      expect(patch.personalityTraits, 'Rasgo propio.');
      expect(patch.toJson().containsKey('ideals'), isFalse);
      expect(patch.toJson().containsKey('backgroundDetail'), isFalse);
    });
  });
}

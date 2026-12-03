import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';
import 'package:opentrpg_dnd5e/catalog/ui/roll_table_widgets.dart';

import 'helpers/app_pump.dart';
import 'helpers/catalog_fakes.dart';
import 'personality_roll_tables_fixtures.dart';

void main() {
  group('roll tables', () {
    const table = RollTable(
      key: 'surge-example',
      name: 'Oleada de ejemplo',
      dice: 'd100',
      subclassIndex: 'pack-chispa',
      entries: [
        RollTableEntry(from: 1, to: 1, text: 'Efecto del uno.'),
        RollTableEntry(from: 2, to: 49, text: 'Efecto bajo.'),
        RollTableEntry(from: 50, to: 51, text: 'Efecto del medio.'),
        RollTableEntry(from: 52, to: 99, text: 'Efecto alto.'),
        RollTableEntry(from: 100, to: 100, text: 'Efecto del cien.'),
      ],
    );
    test('it reads the roll: 00 is 100 and out of range is not valid', () {
      expect(table.faces, 100);
      expect(table.parseRoll('00'), 100);
      expect(table.parseRoll('0'), 100);
      expect(table.parseRoll('101'), isNull);
      expect(table.parseRoll('abc'), isNull);
      expect(table.entryFor(50)!.text, 'Efecto del medio.');
      const d20 = RollTable(key: 'k', name: 'n', dice: 'd20');
      expect(d20.parseRoll('0'), isNull);
      expect(d20.parseRoll('20'), 20);
    });
    testWidgets('shows the result of 1, 50, 100 and 00', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: RollTableLookup(table: table)),
        ),
      );
      expect(find.text('Roll 1d100'), findsOneWidget);
      for (final (input, text) in [
        ('1', 'Efecto del uno.'),
        ('50', 'Efecto del medio.'),
        ('100', 'Efecto del cien.'),
        ('00', 'Efecto del cien.'),
      ]) {
        await tester.enterText(find.byKey(const Key('roll-table-input')), input);
        await tester.pump();
        expect(
          find.descendant(
            of: find.byKey(const Key('roll-table-result')),
            matching: find.text(text),
          ),
          findsOneWidget,
          reason: input,
        );
      }

      await tester.enterText(find.byKey(const Key('roll-table-input')), '101');
      await tester.pump();
      expect(find.byKey(const Key('roll-table-result')), findsNothing);
      expect(find.byKey(const Key('roll-table-error')), findsOneWidget);
    });
    testWidgets('the compendium lists the tables and opens the whole table with a search', (
      tester,
    ) async {
      await pumpRealApp(
        tester,
        location: '/compendium',
        fakes: AppFakes(catalog: FakeCatalogRepository(rollTableList: const [table])),
      );
      await tapKeyPersonalityRollTables(tester, 'tab-tables');
      await tapKeyPersonalityRollTables(tester, 'roll-table-surge-example');
      expect(find.byKey(const Key('roll-table-page')), findsOneWidget);
      expect(find.byKey(const Key('roll-table-entry-52')), findsOneWidget);

      await tester.enterText(find.byKey(const Key('roll-table-search')), 'medio');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('roll-table-entry-50')), findsOneWidget);
      expect(find.byKey(const Key('roll-table-entry-52')), findsNothing);

      await tester.enterText(find.byKey(const Key('roll-table-input')), '00');
      await tester.pumpAndSettle();
      expect(find.text('Efecto del cien.'), findsWidgets);
    });
  });
}

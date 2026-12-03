import 'package:flutter/material.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/ui/selection_grid.dart';

import 'personality_roll_tables_fixtures.dart';

void main() {
  group('personality step', () {
    testWidgets('rolling, choosing and writing travel in the sheet patch', (tester) async {
      final characters = await toPersonalityPersonalityRollTables(tester, 'Cartógrafo de ejemplo');
      expect(find.text('Tirar d3'), findsOneWidget);
      expect(find.text('Tirar d2'), findsNWidgets(4));
      expect(find.text('Legal'), findsOneWidget);
      expect(find.text('Cualquiera'), findsOneWidget);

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
    testWidgets('without tables it only asks for text and "Siguiente" warns without blocking', (
      tester,
    ) async {
      final characters = await toPersonalityPersonalityRollTables(tester, 'Trasfondo sin tablas');
      expect(find.textContaining('Tirar d'), findsNothing);
      expect(find.byType(SelectionTile), findsNothing);
      expect(find.byKey(const Key('personality-text-detail')), findsNothing);

      await tester.enterText(find.byKey(const Key('personality-text-traits-0')), 'Rasgo propio.');
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Personalidad incompleta: falta un rasgo, el ideal, el vínculo y el defecto. '
          'Puedes completarla más tarde en la hoja.',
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

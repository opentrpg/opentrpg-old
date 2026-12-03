import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';

import 'trinket_languages_fixtures.dart';

void main() {
  group('trinket', () {
    const table = [
      Trinket(
        roll: 7,
        templateId: 't-canica',
        index: 'pack-ejemplo-canica',
        name: 'Canica de ejemplo',
        description: 'Texto ficticio.',
      ),
    ];

    Future<TrinketSetup> toEquipment(WidgetTester tester, {List<Trinket> trinkets = table}) async {
      final setup = await trinketToBackground(tester, race: 'dwarf', trinkets: trinkets);
      await trinketNext(tester);
      expect(find.byKey(const Key('step-equipment')), findsOneWidget);
      expect(find.byKey(const Key('equipment-trinket')), findsOneWidget);
      return setup;
    }

    testWidgets('with a table it shows the item and adds it at the end', (tester) async {
      final setup = await toEquipment(tester);
      await tester.enterText(find.byKey(const Key('trinket-roll')), '7');
      await tester.pumpAndSettle();

      final line = find.byKey(const Key('trinket-item'));
      expect(find.descendant(of: line, matching: find.text('Canica de ejemplo')), findsOneWidget);
      expect(find.byKey(const Key('trinket-text')), findsNothing);

      await trinketSubmit(tester);
      expect(setup.inventory.added.map((a) => (a.templateId, a.quantity)).toList(), [
        ('t-canica', 1),
      ]);
    });

    testWidgets('without an entry for the number it asks for the text and adds a custom item', (
      tester,
    ) async {
      final setup = await toEquipment(tester);
      await tester.enterText(find.byKey(const Key('trinket-roll')), '42');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('trinket-item')), findsNothing);
      await tester.enterText(find.byKey(const Key('trinket-text')), 'Un botón de latón');
      await tester.pumpAndSettle();

      await trinketSubmit(tester);
      final added = setup.inventory.added.single;
      expect(added.templateId, isNull);
      expect(added.overrides.name, 'Trinket');
      expect(added.overrides.description, ['Un botón de latón']);
    });

    testWidgets('without a table (SRD only) it also asks for the text', (tester) async {
      await toEquipment(tester, trinkets: const []);
      await tester.enterText(find.byKey(const Key('trinket-roll')), '7');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('trinket-text')), findsOneWidget);
    });

    testWidgets('out of range blocks; "No trinket" adds nothing', (tester) async {
      final setup = await toEquipment(tester);
      await tester.enterText(find.byKey(const Key('trinket-roll')), '101');
      await tester.pumpAndSettle();
      await trinketNext(tester);
      expect(find.text('The trinket roll goes from 1 to 100'), findsWidgets);
      expect(find.byKey(const Key('step-equipment')), findsOneWidget);

      await trinketTap(tester, find.byKey(const Key('trinket-none')));
      await trinketSubmit(tester);
      expect(setup.inventory.added, isEmpty);
    });
  });
}

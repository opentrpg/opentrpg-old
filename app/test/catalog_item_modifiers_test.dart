import 'package:flutter/material.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/l10n/core_localizations.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';
import 'package:opentrpg_dnd5e/catalog/ui/item_detail_page.dart';

import 'helpers/catalog_fakes.dart';
import 'catalog_fixtures.dart';

void main() {
  group('item modifiers', () {
    testWidgets('the item detail lists the readable modifiers', (tester) async {
      final repository = FakeCatalogRepository(
        itemDetails: {
          'i2': const ItemDetail(
            id: 'i2',
            name: 'Guanteletes de Ogro',
            category: 'MagicItem',
            requiresAttunement: true,
            modifiers: [
              ItemModifier(kind: 'AbilitySet', target: 'str', value: 19),
              ItemModifier(kind: 'ArmorClassBonus', value: 1),
              ItemModifier(kind: 'SaveBonus', value: 1),
            ],
          ),
        },
      );
      await tester.pumpWidget(
        scopeCatalog(
          repository,
          const MaterialApp(
            localizationsDelegates: CoreLocalizations.localizationsDelegates,
            home: ItemDetailPage(id: 'i2'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Effects'), findsOneWidget);
      expect(find.text('• Fuerza 19'), findsOneWidget);
      expect(find.text('• +1 CA'), findsOneWidget);
      expect(find.text('• +1 a todas las salvaciones'), findsOneWidget);
    });
  });
}

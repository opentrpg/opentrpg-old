import 'package:flutter/material.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/l10n/core_localizations.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';
import 'package:opentrpg_dnd5e/catalog/ui/item_detail_page.dart';

import 'helpers/catalog_fakes.dart';
import 'catalog_fixtures.dart';

void main() {
  group('detail', () {
    testWidgets('the item shows damage, properties, cost and weight', (tester) async {
      final repository = FakeCatalogRepository(
        itemDetails: {
          'i1': const ItemDetail(
            id: 'i1',
            name: 'Longsword',
            category: 'Weapon',
            subcategory: 'Martial Melee',
            costCp: 1500,
            weightLb: 3,
            damage: ItemDamage(dice: '1d8', type: 'slashing', versatileDice: '1d10'),
            properties: ['Versatile'],
            description: ['A classic blade.'],
          ),
        },
      );
      await tester.pumpWidget(
        scopeCatalog(
          repository,
          const MaterialApp(
            localizationsDelegates: CoreLocalizations.localizationsDelegates,
            home: ItemDetailPage(id: 'i1'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Espada larga'), findsOneWidget);
      expect(find.byKey(const Key('original-name')), findsOneWidget);
      expect(find.text('Longsword'), findsOneWidget);
      expect(
        find.textContaining('Weapon · Cuerpo a cuerpo marcial', findRichText: true),
        findsOneWidget,
      );
      expect(find.textContaining('1d8 cortante', findRichText: true), findsOneWidget);
      expect(find.textContaining('Versatile', findRichText: true), findsWidgets);
      expect(find.textContaining('15 po', findRichText: true), findsOneWidget);
      expect(find.textContaining('3 lb', findRichText: true), findsOneWidget);
      expect(find.text('A classic blade.'), findsOneWidget);
    });
  });
}

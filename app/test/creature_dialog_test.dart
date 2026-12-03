import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/catalog/catalog_models.dart';
import 'package:opentrpg_core/core/catalog/content_original.dart';
import 'package:opentrpg_dnd5e/catalog/data/beast_detail.dart';
import 'package:opentrpg_dnd5e/catalog/data/catalog_repository.dart';
import 'package:opentrpg_dnd5e/encounter/ui/creature_dialog.dart';

import 'helpers/catalog_fakes.dart';
import 'helpers/fakes.dart' show dnd5eSystemsOverride;

Future<void> _open(WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        dnd5eSystemsOverride(),
        catalogRepositoryProvider.overrideWithValue(
          FakeCatalogRepository(
            sourceList: const [
              CatalogSource(id: 'srd', name: 'SRD 5.1'),
              CatalogSource(id: 'sample-pack', name: 'Sample Pack'),
            ],
            beastList: const [
              Beast(index: 'skeleton', name: 'Skeleton', type: 'undead', source: 'srd'),
              Beast(
                index: 'sample-pack-skeleton',
                name: 'Esqueleto de muestra',
                type: 'undead',
                source: 'sample-pack',
                language: 'es',
                original: ContentOriginal(language: 'en', fields: {'name': 'Sample Skeleton'}),
              ),
            ],
          ),
        ),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => pickCreature(context, 'c1'),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('each creature shows the pack it comes from', (tester) async {
    await _open(tester);

    expect(
      find.descendant(
        of: find.byKey(const Key('creature-option-skeleton')),
        matching: find.textContaining('SRD'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('creature-option-sample-pack-skeleton')),
        matching: find.textContaining('Sample Pack'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('the search matches the shown and the original name', (tester) async {
    await _open(tester);

    await tester.enterText(find.byKey(const Key('creature-search')), 'sample skeleton');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('creature-option-sample-pack-skeleton')), findsOneWidget);
    expect(find.byKey(const Key('creature-option-skeleton')), findsNothing);
  });
}

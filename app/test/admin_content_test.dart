import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/admin/domain/content_pack.dart';

import 'helpers/admin_content_helpers.dart';
import 'helpers/content_pack_fakes.dart';
import 'helpers/fakes.dart';

void main() {
  testWidgets('lists the packs with version, date and counts', (tester) async {
    await pumpContentPage(
      tester,
      packs: [
        makeContentPack(),
        makeContentPack(id: 'otro', name: 'Otro Paquete', version: '2.1.0', counts: const {}),
      ],
    );

    expect(find.byKey(const Key('content-pack-reinos-ejemplo')), findsOneWidget);
    expect(find.text('Reinos de Ejemplo'), findsOneWidget);
    expect(find.textContaining('Version 1.0.0'), findsOneWidget);
    expect(find.textContaining('3/14/2026'), findsWidgets);
    expect(find.textContaining('1 subclass · 2 items · 1 spell'), findsOneWidget);
    expect(find.byKey(const Key('content-pack-otro')), findsOneWidget);
    expect(find.byKey(const Key('content-delete-otro')), findsOneWidget);
    expect(find.byKey(const Key('content-import')), findsOneWidget);
  });

  testWidgets('without packs it explains so', (tester) async {
    await pumpContentPage(tester, packs: const []);

    expect(find.byKey(const Key('content-empty')), findsOneWidget);
  });

  testWidgets('importing sends the chosen file and refreshes the list', (tester) async {
    final repository = await pumpContentPage(tester);

    await tester.tap(find.byKey(const Key('content-import')));
    await tester.pumpAndSettle();

    expect(repository.imported, [(path: contentPicked.path, name: contentPicked.name)]);
    expect(find.byKey(const Key('content-pack-mercaderes-ejemplo')), findsOneWidget);
    expect(find.text('Paquete mercaderes-ejemplo'), findsOneWidget);
    expect(find.byKey(const Key('content-import-progress')), findsNothing);
    expect(find.textContaining('imported: 3 items'), findsOneWidget);
    expect(find.byKey(const Key('content-pack-reinos-ejemplo')), findsOneWidget);
  });

  testWidgets('cancelling the picker uploads nothing', (tester) async {
    final repository = await pumpContentPage(tester, picked: null);

    await tester.tap(find.byKey(const Key('content-import')));
    await tester.pumpAndSettle();

    expect(repository.imported, isEmpty);
  });

  testWidgets('validation errors are listed one by one', (tester) async {
    final repository = await pumpContentPage(tester);
    repository.importError = contentPackInvalid([
      'items[3].modifiers[0].kind: Tipo de modificador desconocido.',
      'spells[1].level: El nivel debe estar entre 0 y 9.',
    ]);

    await tester.tap(find.byKey(const Key('content-import')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('content-import-errors')), findsOneWidget);
    expect(
      find.text('items[3].modifiers[0].kind: Tipo de modificador desconocido.'),
      findsOneWidget,
    );
    expect(find.text('spells[1].level: El nivel debe estar entre 0 y 9.'), findsOneWidget);
    expect(find.text('El paquete de contenido tiene 2 errores.'), findsOneWidget);
    expect(find.byKey(const Key('content-import-progress')), findsNothing);
    expect(repository.packs, hasLength(1));

    await tester.tap(find.byKey(const Key('content-import-errors-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('content-import-errors')), findsNothing);
  });

  testWidgets('an error without a list uses a localized message', (tester) async {
    final repository = await pumpContentPage(tester);
    repository.importError = dioError(413);

    await tester.tap(find.byKey(const Key('content-import')));
    await tester.pumpAndSettle();

    expect(find.text('The pack exceeds the maximum allowed size (20 MB).'), findsOneWidget);
    expect(find.byKey(const Key('content-import-errors')), findsNothing);
  });

  testWidgets('shows system, format, dependencies and the base pack mark', (tester) async {
    await pumpContentPage(
      tester,
      packs: [
        makeContentPack(
          id: 'srd',
          name: 'SRD 5.1',
          formatVersion: 0,
          isBase: true,
          counts: const {},
        ),
        makeContentPack(requires: const ['srd']),
      ],
    );

    expect(find.byKey(const Key('content-base-srd')), findsOneWidget);
    expect(find.byKey(const Key('content-base-reinos-ejemplo')), findsNothing);
    expect(find.textContaining('System dnd5e'), findsNWidgets(2));
    expect(find.textContaining('Built in'), findsOneWidget);
    expect(find.textContaining('Format 1'), findsOneWidget);
    expect(find.textContaining('Requires: srd'), findsOneWidget);
    expect(find.byKey(const Key('content-delete-srd')), findsNothing);
    expect(find.byKey(const Key('content-delete-reinos-ejemplo')), findsOneWidget);
  });

  testWidgets('shows the edition and the release date when the pack declares them', (tester) async {
    await pumpContentPage(
      tester,
      packs: [
        makeContentPack(edition: 'Segunda', releasedOn: DateTime(2026, 2, 1)),
        makeContentPack(id: 'otro', name: 'Otro Paquete'),
      ],
    );

    expect(find.textContaining('Edition Segunda'), findsOneWidget);
    expect(find.textContaining('Released on 2/1/2026'), findsOneWidget);
    expect(find.textContaining('Edition'), findsOneWidget);
  });

  test('reads the edition and the release date from the server', () {
    final pack = ContentPack.fromJson({
      'id': 'reinos-ejemplo',
      'name': 'Reinos de Ejemplo',
      'version': '1.0.0',
      'edition': 'Segunda',
      'releasedOn': '2026-02-01',
    });

    expect(pack.edition, 'Segunda');
    expect(pack.releasedOn, DateTime(2026, 2, 1));
    expect(ContentPack.fromJson({'id': 'x', 'edition': null}).releasedOn, isNull);
  });
}

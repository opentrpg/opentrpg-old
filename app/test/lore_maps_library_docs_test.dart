import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/files/external_file_opener.dart';

import 'helpers/content_fakes.dart';

import 'lore_maps_library_adapters_fixtures.dart';
import 'lore_maps_library_data_fixtures.dart';
import 'lore_maps_library_fixtures.dart';

void main() {
  group('library', () {
    testWidgets('the list shows the documents with their state and the download button', (
      tester,
    ) async {
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/library',
        library: FakeLibraryRepository(documents: libraryDocs),
      );
      expect(find.text('Reglas básicas'), findsOneWidget);
      expect(find.text('La Mina Perdida'), findsOneWidget);
      expect(find.text('Rules · 120 pp. · 2,0 MB'), findsOneWidget);
      expect(find.byKey(const Key('library-download-d1')), findsOneWidget);
      expect(find.byKey(const Key('library-download-d2')), findsOneWidget);
      expect(find.text('Not downloaded'), findsNWidgets(2));
      expect(find.byKey(const Key('library-upload')), findsNothing);
    });

    testWidgets('downloading shows the "disponible" state and the download can be deleted', (
      tester,
    ) async {
      final files = FakeFilesRepository();
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/library',
        library: FakeLibraryRepository(documents: libraryDocs),
        files: files,
      );
      await tester.tap(find.byKey(const Key('library-download-d2')));
      await tester.pumpAndSettle();

      expect(files.downloads, ['/api/v1/files/f-d2']);
      expect(find.byKey(const Key('library-remove-d2')), findsOneWidget);
      expect(find.byKey(const Key('library-download-d2')), findsNothing);
      expect(find.text('Available offline'), findsOneWidget);

      await tester.tap(find.byKey(const Key('library-remove-d2')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('library-download-d2')), findsOneWidget);
      expect(find.text('Download removed.'), findsOneWidget);
    });

    testWidgets('an already downloaded document shows as available offline', (tester) async {
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/library',
        library: FakeLibraryRepository(documents: libraryDocs),
        storage: FakeLibraryStorage({'d1'}),
      );
      expect(find.byKey(const Key('library-remove-d1')), findsOneWidget);
      expect(find.byKey(const Key('library-download-d2')), findsOneWidget);
    });

    testWidgets('tapping a document downloads it and opens it with a system app', (tester) async {
      final files = FakeFilesRepository();
      final opener = FakeExternalOpener(ExternalOpenResult.opened);
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/library',
        library: FakeLibraryRepository(documents: libraryDocs),
        files: files,
        overrides: [externalFileOpenerProvider.overrideWithValue(opener)],
      );
      await tester.tap(find.text('La Mina Perdida'));
      await tester.pumpAndSettle();

      expect(files.downloads, ['/api/v1/files/f-d2']);
      expect(opener.opened, [('/fake/library/d2.pdf', 'application/pdf')]);
      expect(find.byKey(const Key('library-open-failed')), findsNothing);
      expect(find.text('visor d2'), findsNothing);

      await tester.tap(find.text('La Mina Perdida'));
      await tester.pumpAndSettle();
      expect(files.downloads, hasLength(1));
      expect(opener.opened, hasLength(2));
    });

    testWidgets('without a PDF app it offers to view it in the app', (tester) async {
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/library',
        library: FakeLibraryRepository(documents: libraryDocs),
        storage: FakeLibraryStorage({'d1'}),
        overrides: [
          externalFileOpenerProvider.overrideWithValue(
            FakeExternalOpener(ExternalOpenResult.noApp),
          ),
        ],
      );
      await tester.tap(find.text('Reglas básicas'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('library-open-failed')), findsOneWidget);
      expect(find.textContaining('There is no app to open PDFs'), findsOneWidget);
      await tester.tap(find.text('View in the app'));
      await tester.pumpAndSettle();
      expect(find.text('visor d1'), findsOneWidget);
    });

    testWidgets('the document menu opens the built-in viewer', (tester) async {
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/library',
        library: FakeLibraryRepository(documents: libraryDocs),
      );
      await tester.tap(find.byKey(const Key('library-menu-d2')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('library-view-d2')));
      await tester.pumpAndSettle();
      expect(find.text('visor d2'), findsOneWidget);
    });

    testWidgets('searches by text and filters by category', (tester) async {
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/library',
        library: FakeLibraryRepository(documents: libraryDocs),
      );
      await tester.enterText(find.byKey(const Key('library-search')), 'nivel 1');
      await tester.pumpAndSettle();
      expect(find.text('La Mina Perdida'), findsOneWidget);
      expect(find.text('Reglas básicas'), findsNothing);

      await tester.enterText(find.byKey(const Key('library-search')), '');
      await tester.tap(find.byKey(const Key('library-category-Rules')));
      await tester.pumpAndSettle();
      expect(find.text('Reglas básicas'), findsOneWidget);
      expect(find.text('La Mina Perdida'), findsNothing);
    });
  });
}

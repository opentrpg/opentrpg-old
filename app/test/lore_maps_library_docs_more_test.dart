import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/auth/user_dto.dart';
import 'package:opentrpg_core/core/storage/local_preferences.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/library/data/library_controllers.dart';
import 'package:opentrpg_core/features/library/data/library_repository.dart';
import 'package:opentrpg_core/features/library/data/library_storage.dart';
import 'package:opentrpg_core/features/library/data/models.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/app_pump.dart';
import 'helpers/content_fakes.dart';
import 'helpers/fakes.dart';

import 'lore_maps_library_data_fixtures.dart';
import 'lore_maps_library_fixtures.dart';

void main() {
  group('library: roles and offline', () {
    testWidgets('the administrator sees upload and delete on every document', (
      tester,
    ) async {
      final repository = FakeLibraryRepository(documents: libraryDocs);
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/library',
        library: repository,
        userRole: UserRole.admin,
      );
      expect(find.byKey(const Key('library-upload')), findsOneWidget);
      await tester.tap(find.byKey(const Key('library-menu-d1')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('library-view-d1')), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
      await tester.tapAt(Offset.zero);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('library-menu-d2')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-action')));
      await tester.pumpAndSettle();
      expect(repository.deleted, ['d2']);
      expect(find.text('La Mina Perdida'), findsNothing);
    });

    testWidgets('in the campaign the DM recommends documents and the player cannot', (
      tester,
    ) async {
      final repository = FakeLibraryRepository(documents: libraryDocs);
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/campaigns/c1/library',
        role: CampaignRole.dm,
        library: repository,
      );
      await tester.tap(find.byKey(const Key('library-recommend-d2')));
      await tester.pumpAndSettle();
      expect(repository.recommended, {'d2'});

      await tester.tap(find.byKey(const Key('library-filter-recommended')));
      await tester.pumpAndSettle();
      expect(find.text('La Mina Perdida'), findsOneWidget);
      expect(find.text('Reglas básicas'), findsNothing);
    });

    testWidgets('a player sees the recommended ones but not the recommend button', (tester) async {
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/campaigns/c1/library',
        library: FakeLibraryRepository(documents: libraryDocs, recommended: ['d2']),
      );
      expect(find.byKey(const Key('library-recommend-d2')), findsNothing);
      expect(find.byKey(const Key('library-recommend-d1')), findsNothing);
    });

    testWidgets('the campaign links to the recommended documents', (tester) async {
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/campaigns/c1',
        library: FakeLibraryRepository(documents: libraryDocs),
      );
      await openGeneralSection(tester, 'settings');
      await tester.tap(find.byKey(const Key('campaign-documents')));
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text('Library')),
        findsOneWidget,
      );
      expect(find.text('Reglas básicas'), findsOneWidget);
    });

    testWidgets('the Library card of General opens the campaign documents', (tester) async {
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/campaigns/c1',
        library: FakeLibraryRepository(documents: libraryDocs),
      );
      await openGeneralSection(tester, 'library');
      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text('Library')),
        findsOneWidget,
      );
      expect(find.text('Reglas básicas'), findsOneWidget);
    });

    test('offline the last saved list is used', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repository = FakeLibraryRepository(documents: libraryDocs);
      final container = ProviderContainer(
        overrides: [
          libraryRepositoryProvider.overrideWithValue(repository),
          libraryStorageProvider.overrideWithValue(FakeLibraryStorage()),
          localPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container.dispose);

      final online = await container.read(libraryControllerProvider.future);
      expect(online.offline, isFalse);
      expect(online.documents, hasLength(2));

      repository.error = dioError(null);
      await container.read(libraryControllerProvider.notifier).reload();
      final offline = container.read(libraryControllerProvider).requireValue;
      expect(offline.offline, isTrue);
      expect(offline.documents.map((d) => d.title), ['Reglas básicas', 'La Mina Perdida']);
    });

    test('offline with no saved list the error is shown', () async {
      final repository = FakeLibraryRepository()..error = dioError(null);
      final container = ProviderContainer(
        overrides: [
          libraryRepositoryProvider.overrideWithValue(repository),
          libraryStorageProvider.overrideWithValue(FakeLibraryStorage()),
        ],
      );
      addTearDown(container.dispose);
      await expectLater(
        container.read(libraryControllerProvider.future),
        throwsA(isA<DioException>()),
      );
    });

    test('the last page read is saved with the key library.<id>.page', () {
      expect(libraryPageKey('abc'), 'library.abc.page');
    });
  });
}

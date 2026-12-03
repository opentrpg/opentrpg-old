import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:opentrpg_core/core/auth/auth_controller.dart';
import 'package:opentrpg_core/core/auth/auth_state.dart';
import 'package:opentrpg_core/core/auth/user_dto.dart';
import 'package:opentrpg_core/core/files/files_repository.dart';
import 'package:opentrpg_core/core/router/app_router.dart';
import 'package:opentrpg_core/core/storage/local_preferences.dart';
import 'package:opentrpg_core/features/campaigns/data/campaigns_repository.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/characters/ui/character_page.dart';
import 'package:opentrpg_core/features/items/data/inventory_repository.dart';
import 'package:opentrpg_core/features/library/data/library_repository.dart';
import 'package:opentrpg_core/features/library/data/library_storage.dart';
import 'package:opentrpg_core/features/library/ui/library_page.dart';
import 'package:opentrpg_core/features/lore/data/lore_repository.dart';
import 'package:opentrpg_core/features/lore/ui/lore_editor_page.dart';
import 'package:opentrpg_core/features/lore/ui/lore_entry_page.dart';
import 'package:opentrpg_core/features/maps/data/maps_repository.dart';
import 'package:opentrpg_core/features/maps/ui/map_viewer_page.dart';
import 'package:opentrpg_core/features/session/data/messages_repository.dart';
import 'package:opentrpg_dnd5e/catalog/data/catalog_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/app_pump.dart';
import 'helpers/catalog_fakes.dart';
import 'helpers/character_fakes.dart';
import 'helpers/content_fakes.dart';
import 'helpers/fake_realtime_hub.dart';
import 'helpers/fakes.dart';
import 'helpers/item_fakes.dart';
import 'helpers/motion.dart';
import 'helpers/party_fakes.dart';

Future<void> pumpLoreMapsLibraryApp(
  WidgetTester tester, {
  required String location,
  CampaignRole role = CampaignRole.player,
  FakeLoreRepository? lore,
  FakeMapsRepository? maps,
  FakeLibraryRepository? library,
  FakeLibraryStorage? storage,
  FakeFilesRepository? files,
  FakeCharactersRepository? characters,
  UserRole userRole = UserRole.user,
  SharedPreferences? prefs,
  FakeRealtimeHub? hub,
  List<Override> overrides = const [],
}) async {
  final router = buildTestRouter(
    location: location,
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(body: Text('inicio')),
      ),
      GoRoute(
        path: AppRoutes.campaignLoreNew,
        builder: (_, state) => LoreEditorPage(campaignId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.campaignLoreEntry,
        builder: (_, state) => LoreEntryPage(
          campaignId: state.pathParameters['id']!,
          entryId: state.pathParameters['entryId']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.campaignMap,
        builder: (_, state) => MapViewerPage(
          campaignId: state.pathParameters['id']!,
          mapId: state.pathParameters['mapId']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.campaignLibrary,
        builder: (_, state) => LibraryPage(campaignId: state.pathParameters['id']),
      ),
      GoRoute(path: AppRoutes.library, builder: (_, _) => const LibraryPage()),
      GoRoute(
        path: AppRoutes.libraryViewer,
        builder: (_, state) => Scaffold(body: Text('visor ${state.pathParameters['docId']}')),
      ),
      GoRoute(
        path: AppRoutes.characterDetail,
        builder: (_, state) => CharacterPage(characterId: state.pathParameters['id']!),
      ),
    ],
  );
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final fakeStorage = storage ?? FakeLibraryStorage();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        messagesRepositoryProvider.overrideWithValue(FakeMessagesRepository()),
        fakeRealtimeOverride(hub),
        authControllerProvider.overrideWith(
          () => FixedAuthController(AuthSignedIn(makeUser(role: userRole))),
        ),
        campaignsRepositoryProvider.overrideWithValue(
          FakeCampaignsRepository(campaigns: [makeCampaign(myRole: role)]),
        ),
        loreRepositoryProvider.overrideWithValue(
          lore ?? FakeLoreRepository(isDm: role.isAtLeastDm),
        ),
        mapsRepositoryProvider.overrideWithValue(
          maps ?? FakeMapsRepository(isDm: role.isAtLeastDm),
        ),
        libraryRepositoryProvider.overrideWithValue(library ?? FakeLibraryRepository()),
        libraryStorageProvider.overrideWithValue(fakeStorage),
        filesRepositoryProvider.overrideWithValue(
          files ?? FakeFilesRepository(storage: fakeStorage),
        ),
        ...fakeCharactersOverrides(characters ?? FakeCharactersRepository(isDm: role.isAtLeastDm)),
        inventoryRepositoryProvider.overrideWithValue(FakeInventoryRepository()),
        catalogRepositoryProvider.overrideWithValue(FakeCatalogRepository()),
        localPreferencesProvider.overrideWithValue(prefs),
        fakeImageLoaderOverride(),
        ...overrides,
      ],
      child: MaterialApp.router(routerConfig: router, builder: reducedMotionBuilder),
    ),
  );
  await tester.pumpAndSettle();
}

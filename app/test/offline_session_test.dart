import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/auth/auth_controller.dart';
import 'package:opentrpg_core/core/auth/auth_repository.dart';
import 'package:opentrpg_core/core/auth/auth_state.dart';
import 'package:opentrpg_core/core/auth/cached_user_store.dart';
import 'package:opentrpg_core/core/auth/token_storage.dart';
import 'package:opentrpg_core/core/cache/response_cache.dart';
import 'package:opentrpg_core/core/cache/stale_data.dart';
import 'package:opentrpg_core/core/files/file_disk_cache.dart';
import 'package:opentrpg_core/core/network/api_client.dart';
import 'package:opentrpg_core/core/network/connectivity.dart';
import 'package:opentrpg_core/core/storage/local_preferences.dart';
import 'package:opentrpg_core/features/library/data/library_controllers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fakes.dart';
import 'helpers/offline_helpers.dart';

void main() {
  group('offline session', () {
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({
        CachedUserStore.key: jsonEncode(makeUser(displayName: 'Guardado').toJson()),
      });
      prefs = await SharedPreferences.getInstance();
    });

    ProviderContainer open(FakeAuthRepository repository, FakeTokenStorage storage) {
      final container = ProviderContainer(
        overrides: [
          tokenStorageProvider.overrideWithValue(storage),
          authRepositoryProvider.overrideWithValue(repository),
          localPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container.dispose);
      container.listen(authControllerProvider, (_, _) {});
      return container;
    }

    test('if /auth/me fails for network it enters with the saved user', () async {
      final storage = FakeTokenStorage()..refresh = 'refresh-1';
      final repository = FakeAuthRepository(storage: storage, meError: dioError(null));
      final container = open(repository, storage);
      await offlineSettle();

      final state = container.read(authControllerProvider);
      expect(state, isA<AuthSignedIn>());
      expect((state as AuthSignedIn).user.displayName, 'Guardado');
      expect(state.isOffline, isTrue);
      expect(container.read(connectivityProvider).isOffline, isTrue);
      expect(container.read(canWriteProvider), isFalse);
    });

    test('when the network returns it confirms the session with the server', () async {
      final storage = FakeTokenStorage()..refresh = 'refresh-1';
      final repository = FakeAuthRepository(storage: storage, meError: dioError(null));
      final container = open(repository, storage);
      await offlineSettle();

      repository
        ..meError = null
        ..meUser = makeUser(displayName: 'Actualizado');
      container.read(connectivityProvider.notifier).reportRequestSucceeded();
      await offlineSettle();

      final state = container.read(authControllerProvider) as AuthSignedIn;
      expect(state.isOffline, isFalse);
      expect(state.user.displayName, 'Actualizado');
      expect(container.read(cachedUserStoreProvider).read()!.displayName, 'Actualizado');
    });

    test('a 401 does not use the saved user', () async {
      final storage = FakeTokenStorage()..refresh = 'refresh-1';
      final repository = FakeAuthRepository(storage: storage, meError: dioError(401));
      final container = open(repository, storage);
      await offlineSettle();

      expect(container.read(authControllerProvider), isA<AuthSignedOut>());
    });

    test('without a saved user it returns to the login', () async {
      await prefs.remove(CachedUserStore.key);
      final storage = FakeTokenStorage()..refresh = 'refresh-1';
      final repository = FakeAuthRepository(storage: storage, meError: dioError(null));
      final container = open(repository, storage);
      await offlineSettle();

      expect(container.read(authControllerProvider), isA<AuthSignedOut>());
    });

    test('login saves the user and logout forgets it along with the cache', () async {
      await prefs.remove(CachedUserStore.key);
      final storage = FakeTokenStorage();
      final repository = FakeAuthRepository(storage: storage, loginUser: makeUser());
      final cache = InMemoryResponseCache();
      await cache.write('/api/v1/campaigns', '[]', DateTime.utc(2026));
      final container = ProviderContainer(
        overrides: [
          tokenStorageProvider.overrideWithValue(storage),
          authRepositoryProvider.overrideWithValue(repository),
          localPreferencesProvider.overrideWithValue(prefs),
          responseCacheProvider.overrideWithValue(cache),
          fileDiskCacheProvider.overrideWithValue(FakeDiskCache()),
        ],
      );
      addTearDown(container.dispose);
      container.listen(authControllerProvider, (_, _) {});
      await offlineSettle();

      await container.read(authControllerProvider.notifier).login('user@example.com', 'x');
      expect(prefs.getString(CachedUserStore.key), isNotNull);

      await container.read(authControllerProvider.notifier).logout();
      await offlineSettle();
      expect(prefs.getString(CachedUserStore.key), isNull);
      expect(cache.entries, isEmpty);
    });
  });

  group('biblioteca', () {
    test('the saved list is marked offline', () async {
      final adapter = ScriptedAdapter()
        ..body = [
          {'id': 'd1', 'title': 'Reglas básicas', 'category': 'Rules', 'fileId': 'f1'},
        ];
      final container = ProviderContainer(
        overrides: [
          apiClientProvider.overrideWith(
            (ref) => offlineClient(
              adapter,
              InMemoryResponseCache(),
              onFreshness: (key, since) => ref.read(staleDataProvider.notifier).report(key, since),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      container.listen(libraryControllerProvider, (_, _) {});

      final online = await container.read(libraryControllerProvider.future);
      expect(online.offline, isFalse);

      adapter.offline = true;
      await container.read(libraryControllerProvider.notifier).reload();
      final offline = container.read(libraryControllerProvider).requireValue;
      expect(offline.offline, isTrue);
      expect(offline.documents.single.title, 'Reglas básicas');
    });
  });
}

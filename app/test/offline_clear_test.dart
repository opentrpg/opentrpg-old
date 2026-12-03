import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/home.dart';
import 'package:opentrpg_core/core/auth/auth_controller.dart';
import 'package:opentrpg_core/core/auth/auth_repository.dart';
import 'package:opentrpg_core/core/auth/auth_state.dart';
import 'package:opentrpg_core/core/auth/token_storage.dart';
import 'package:opentrpg_core/core/cache/cached_result.dart';
import 'package:opentrpg_core/core/cache/response_cache.dart';
import 'package:opentrpg_core/core/cache/stale_data.dart';
import 'package:opentrpg_core/core/files/file_disk_cache.dart';
import 'package:opentrpg_core/core/server/server_config_controller.dart';
import 'package:opentrpg_core/l10n/core_localizations.dart';

import 'helpers/fakes.dart';
import 'helpers/session_fakes.dart';
import 'helpers/offline_helpers.dart';

void main() {
  group('vaciar caché', () {
    testWidgets('el menú de usuario vacía la caché tras confirmar', (tester) async {
      final cache = InMemoryResponseCache();
      await cache.write('/api/v1/campaigns', '[]', DateTime.utc(2026));
      final files = FakeDiskCache();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(
              () => FixedAuthController(AuthSignedIn(makeUser())),
            ),
            fakeCampaignsOverride,
            fakeServerConfigOverride(),
            fakeServerInfoOverride,
            sessionsOverride(FakeSessionsRepository()),
            responseCacheProvider.overrideWithValue(cache),
            fileDiskCacheProvider.overrideWithValue(files),
          ],
          child: const MaterialApp(
            localizationsDelegates: CoreLocalizations.localizationsDelegates,
            home: ProfilePage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.byKey(const Key('home-clear-cache')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.byKey(const Key('home-clear-cache')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('home-clear-cache')));
      await tester.pumpAndSettle();
      expect(find.text('Clear cache'), findsNWidgets(2));
      await tester.tap(find.byKey(const Key('confirm-action')));
      await tester.pumpAndSettle();

      expect(cache.entries, isEmpty);
      expect(files.cleared, isTrue);
      expect(find.text('Cache cleared.'), findsOneWidget);
    });

    test('cambiar de servidor vacía la caché', () async {
      final cache = InMemoryResponseCache();
      await cache.write('/api/v1/campaigns', '[]', DateTime.utc(2026));
      final files = FakeDiskCache();
      final storage = FakeTokenStorage()..refresh = 'refresh-1';
      final container = ProviderContainer(
        overrides: [
          fakeServerConfigOverride(),
          tokenStorageProvider.overrideWithValue(storage),
          authRepositoryProvider.overrideWithValue(
            FakeAuthRepository(storage: storage, meUser: makeUser()),
          ),
          responseCacheProvider.overrideWithValue(cache),
          fileDiskCacheProvider.overrideWithValue(files),
        ],
      );
      addTearDown(container.dispose);
      container.listen(authControllerProvider, (_, _) {});
      await offlineSettle();
      container.read(staleDataProvider.notifier).report('/api/v1/campaigns', DateTime.utc(2026));

      await container.read(serverConfigProvider.notifier).setBaseUrl('http://otro.example.com');
      await offlineSettle();

      expect(cache.entries, isEmpty);
      expect(files.cleared, isTrue);
      expect(container.read(staleDataProvider), isEmpty);
      expect(container.read(authControllerProvider), isA<AuthSignedOut>());
    });
  });

  group('CachedResult', () {
    test('parsers de objetos y listas', () {
      final one = parseObject((json) => json['id'] as String)({'id': 'a'});
      final many = parseList((json) => json['id'] as String)([
        {'id': 'a'},
        {'id': 'b'},
      ]);
      expect(one, 'a');
      expect(many, ['a', 'b']);
    });
  });
}

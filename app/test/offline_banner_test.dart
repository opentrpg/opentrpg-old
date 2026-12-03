import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/auth/auth_controller.dart';
import 'package:opentrpg_core/core/auth/auth_state.dart';
import 'package:opentrpg_core/core/auth/token_storage.dart';
import 'package:opentrpg_core/core/cache/response_cache.dart';
import 'package:opentrpg_core/core/cache/stale_data.dart';
import 'package:opentrpg_core/core/network/api_client.dart';
import 'package:opentrpg_core/core/network/connectivity.dart';
import 'package:opentrpg_core/core/ui/offline_widgets.dart';
import 'package:opentrpg_core/features/home.dart';
import 'package:opentrpg_core/features/campaigns/ui/campaigns_page.dart';
import 'package:opentrpg_core/l10n/core_l10n.dart';

import 'helpers/fakes.dart';
import 'helpers/session_fakes.dart';
import 'helpers/offline_helpers.dart';

void main() {
  group('offline banner', () {
    test('text with the age of the data', () {
      final now = DateTime(2026, 10, 5, 12);
      expect(offlineBannerText(now, now), 'Offline · data from a moment ago');
      expect(describeDataAge(now.subtract(const Duration(minutes: 5)), now), '5 min ago');
      expect(describeDataAge(now.subtract(const Duration(hours: 3)), now), '3 h ago');
      expect(describeDataAge(now.subtract(const Duration(days: 1)), now), '1 day ago');
      expect(describeDataAge(now.subtract(const Duration(days: 4)), now), '4 days ago');
    });

    testWidgets('home shows the saved campaigns and the notice when there is no network', (
      tester,
    ) async {
      final adapter = ScriptedAdapter()..offline = true;
      final cache = InMemoryResponseCache();
      await cache.write(
        '/api/v1/campaigns',
        jsonEncode([offlineCampaignJson(name: 'Campaña sin red')]),
        DateTime.now().toUtc().subtract(const Duration(hours: 2)),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(
              () => FixedAuthController(AuthSignedIn(makeUser())),
            ),
            fakeServerConfigOverride(),
            fakeServerInfoOverride,
            sessionsOverride(FakeSessionsRepository()),
            apiClientProvider.overrideWith(
              (ref) => offlineClient(
                adapter,
                cache,
                onFreshness: (key, since) =>
                    ref.read(staleDataProvider.notifier).report(key, since),
              ),
            ),
          ],
          child: const MaterialApp(
            localizationsDelegates: coreLocalizationsDelegates,
            home: HomePage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Campaña sin red'), findsOneWidget);
      expect(find.byKey(const Key('offline-banner')), findsOneWidget);
      expect(find.text('Offline · data from 2 h ago'), findsOneWidget);
    });

    testWidgets('does not appear with fresh data', (tester) async {
      final adapter = ScriptedAdapter()..body = [offlineCampaignJson(name: 'Con red')];
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(
              () => FixedAuthController(AuthSignedIn(makeUser())),
            ),
            fakeServerConfigOverride(),
            fakeServerInfoOverride,
            sessionsOverride(FakeSessionsRepository()),
            apiClientProvider.overrideWith(
              (ref) => offlineClient(
                adapter,
                InMemoryResponseCache(),
                onFreshness: (key, since) =>
                    ref.read(staleDataProvider.notifier).report(key, since),
              ),
            ),
          ],
          child: const MaterialApp(
            localizationsDelegates: coreLocalizationsDelegates,
            home: HomePage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Con red'), findsOneWidget);
      expect(find.byKey(const Key('offline-banner')), findsNothing);
    });
  });

  group('offline writes', () {
    testWidgets('the new campaign button is disabled with the tooltip', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            fakeCampaignsOverride,
            connectivitySourceProvider.overrideWithValue(const FixedSource(false)),
          ],
          child: const MaterialApp(
            localizationsDelegates: coreLocalizationsDelegates,
            home: CampaignsPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final create = tester.widget<ButtonStyleButton>(find.byKey(const Key('campaigns-new')));
      expect(create.onPressed, isNull);
      final import = tester.widget<ButtonStyleButton>(
        find.byKey(const Key('campaigns-empty-import')),
      );
      expect(import.onPressed, isNull);
      expect(find.byTooltip(needsConnectionMessage), findsNWidgets(2));

      await tester.tap(find.byKey(const Key('campaigns-new')), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.text('New campaign'), findsOneWidget);
    });

    test('a network failure disables writes and a success re-enables them', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(canWriteProvider), isTrue);
      container.read(connectivityProvider.notifier).reportRequestFailed();
      expect(container.read(canWriteProvider), isFalse);
      container.read(connectivityProvider.notifier).reportRequestSucceeded();
      expect(container.read(canWriteProvider), isTrue);
    });

    test('the client reports the result of any request', () async {
      final adapter = ScriptedAdapter()..offline = true;
      final container = ProviderContainer(
        overrides: [
          fakeServerConfigOverride(),
          tokenStorageProvider.overrideWithValue(FakeTokenStorage()),
        ],
      );
      addTearDown(container.dispose);
      final dio = container.read(apiClientProvider).dio..httpClientAdapter = adapter;

      await expectLater(dio.get<void>('/api/v1/campaigns'), throwsA(isA<DioException>()));
      expect(container.read(connectivityProvider).isOffline, isTrue);
      expect(dio.httpClientAdapter, isNot(same(adapter)));

      adapter.offline = false;
      dio.httpClientAdapter = adapter;
      await dio.get<Object?>('/api/v1/campaigns');
      expect(container.read(connectivityProvider).isOffline, isFalse);
    });
  });
}

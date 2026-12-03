import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/auth/auth_repository.dart';
import 'package:opentrpg_core/core/auth/auth_state.dart';
import 'package:opentrpg_core/core/auth/token_storage.dart';
import 'package:opentrpg_core/core/network/api_client.dart';
import 'package:opentrpg_core/core/network/api_error.dart';
import 'package:opentrpg_core/core/router/app_router.dart';
import 'package:opentrpg_core/core/server/certificate_pinning.dart';
import 'package:opentrpg_core/core/server/server_config.dart';
import 'package:opentrpg_core/core/server/server_config_controller.dart';
import 'package:opentrpg_core/core/server/server_config_repository.dart';

import 'helpers/fakes.dart';

void main() {
  group('cliente HTTP', () {
    test(
      'without a configured URL it fails before requesting anything with a clear message',
      () async {
        final container = ProviderContainer(
          overrides: [
            serverConfigRepositoryProvider.overrideWithValue(FakeServerConfigRepository()),
            tokenStorageProvider.overrideWithValue(FakeTokenStorage()),
          ],
        );
        addTearDown(container.dispose);

        final dio = container.read(apiClientProvider).dio;
        Object? caught;
        try {
          await dio.get<dynamic>('/api/v1/app/info');
        } catch (e) {
          caught = e;
        }

        expect(caught, isA<DioException>());
        expect((caught! as DioException).error, isA<ServerNotConfiguredException>());
        expect(describeApiError(caught), 'You have not set up the server yet.');
      },
    );

    test(
      'the client takes the baseUrl from the configuration and is recreated when it changes',
      () async {
        final container = ProviderContainer(
          overrides: [
            serverConfigRepositoryProvider.overrideWithValue(
              FakeServerConfigRepository(ServerConfig(baseUrl: 'http://a.example.com')),
            ),
            tokenStorageProvider.overrideWithValue(FakeTokenStorage()),
            authRepositoryProvider.overrideWithValue(
              FakeAuthRepository(storage: FakeTokenStorage()),
            ),
          ],
        );
        addTearDown(container.dispose);

        expect(container.read(apiClientProvider).dio.options.baseUrl, 'http://a.example.com');
        await container.read(serverConfigProvider.notifier).setBaseUrl('http://b.example.com');
        expect(container.read(apiClientProvider).dio.options.baseUrl, 'http://b.example.com');
      },
    );
  });

  group('certificate fingerprint', () {
    test('SHA-256 in hexadecimal with colons and tolerant comparison', () {
      expect(
        certificateFingerprint(const []),
        'E3:B0:C4:42:98:FC:1C:14:9A:FB:F4:C8:99:6F:B9:24:'
        '27:AE:41:E4:64:9B:93:4C:A4:95:99:1B:78:52:B8:55',
      );
      expect(fingerprintsMatch('ab:cd:EF', 'ABCDef'), isTrue);
      expect(fingerprintsMatch('ab:cd:ee', 'ABCDEF'), isFalse);
    });
  });

  group('authRedirect without a server', () {
    test('todo va a /server salvo /server', () {
      for (final auth in [const AuthUnknown(), const AuthSignedOut(), AuthSignedIn(makeUser())]) {
        expect(authRedirect(auth, '/', hasServer: false), AppRoutes.server);
        expect(authRedirect(auth, AppRoutes.login, hasServer: false), AppRoutes.server);
        expect(authRedirect(auth, AppRoutes.server, hasServer: false), isNull);
      }
    });

    test('with a server, /server is reachable with and without a session', () {
      expect(authRedirect(const AuthSignedOut(), AppRoutes.server), isNull);
      expect(authRedirect(AuthSignedIn(makeUser()), AppRoutes.server), isNull);
      expect(authRedirect(const AuthUnknown(), AppRoutes.server), isNull);
    });
  });
}

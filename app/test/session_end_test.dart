import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/auth/auth_controller.dart';
import 'package:opentrpg_core/core/auth/auth_repository.dart';
import 'package:opentrpg_core/core/auth/auth_state.dart';
import 'package:opentrpg_core/core/auth/session_end.dart';
import 'package:opentrpg_core/core/cache/response_cache.dart';
import 'package:opentrpg_core/core/network/api_client.dart';
import 'package:opentrpg_core/core/network/api_error.dart';
import 'package:opentrpg_core/core/network/connectivity.dart';
import 'package:opentrpg_core/core/router/app_router.dart';

import 'helpers/auth_server_fake.dart';
import 'helpers/fakes.dart';

FakeTokenStorage _signedIn() => FakeTokenStorage()
  ..access = 'access-valid'
  ..refresh = 'refresh-0'
  ..expiry = DateTime.now().toUtc().add(const Duration(hours: 1));

void main() {
  group('a rejected renewal ends the session', () {
    test('it keeps the user on screen, read only, with the cached data', () async {
      final server = FakeAuthServer();
      final cache = InMemoryResponseCache();
      final storage = _signedIn();
      final container = await authServerContainer(server, storage, cache: cache);
      addTearDown(container.dispose);
      final client = container.read(apiClientProvider);
      server.body = const ['cached'];
      await client.getCached('/api/v1/campaigns', parse: (json) => json);

      server
        ..valid = 'access-other'
        ..refreshStatus = 401;
      final result = await client.getCached('/api/v1/campaigns', parse: (json) => json);

      expect(result.isStale, isTrue);
      expect(result.data, ['cached']);
      expect(container.read(authControllerProvider), isA<AuthSignedIn>());
      expect(container.read(sessionEndProvider)?.email, 'user@example.com');
      expect(container.read(canWriteProvider), isFalse);
      expect(storage.refresh, isNull);
    });

    test('later calls fail as session ended and a write asks again', () async {
      final server = FakeAuthServer();
      final container = await authServerContainer(server, _signedIn());
      addTearDown(container.dispose);
      server
        ..valid = 'access-other'
        ..refreshStatus = 401;
      await expectLater(container.read(authRepositoryProvider).me(), throwsA(isA<DioException>()));
      final calls = server.requests.length;

      final Object error = await container
          .read(authRepositoryProvider)
          .updateLanguage('en')
          .then<Object>((_) => 'no error', onError: (Object e) => e);

      expect(isSessionEnded(error), isTrue);
      expect(describeApiError(error), 'Your session has expired. Sign in again.');
      expect(server.requests, hasLength(calls));
      expect(container.read(sessionEndProvider)?.prompts, 2);
    });

    test('signing in again keeps the email and goes back to the screen', () async {
      final server = FakeAuthServer();
      final container = await authServerContainer(server, _signedIn());
      addTearDown(container.dispose);
      server
        ..valid = 'access-other'
        ..refreshStatus = 401;
      await expectLater(container.read(authRepositoryProvider).me(), throwsA(anything));

      await container
          .read(authControllerProvider.notifier)
          .signInAgain(location: '/campaigns/c1/player');

      expect(container.read(authControllerProvider), isA<AuthSignedOut>());
      expect(container.read(sessionEndProvider), isNull);
      final back = container.read(signInReturnProvider);
      expect(back?.email, 'user@example.com');
      expect(
        authRedirect(AuthSignedIn(makeUser()), AppRoutes.login, returnTo: back),
        '/campaigns/c1/player',
      );
      expect(
        authRedirect(AuthSignedIn(makeUser(id: 'u2')), AppRoutes.login, returnTo: back),
        AppRoutes.home,
      );
    });
  });

  test('a renewal that cannot reach the server leaves the app offline, not signed out', () async {
    final server = FakeAuthServer();
    final container = await authServerContainer(server, _signedIn());
    addTearDown(container.dispose);
    server
      ..valid = 'access-other'
      ..refreshOffline = true;

    final Object error = await container
        .read(authRepositoryProvider)
        .me()
        .then<Object>((_) => 'no error', onError: (Object e) => e);

    expect(isNetworkFailure(error), isTrue);
    expect(container.read(sessionEndProvider), isNull);
    expect(container.read(connectivityProvider).isOffline, isTrue);
    expect(container.read(authControllerProvider), isA<AuthSignedIn>());
  });

  test('a server error on renewal is not a session end either', () async {
    final server = FakeAuthServer();
    final container = await authServerContainer(server, _signedIn());
    addTearDown(container.dispose);
    server
      ..valid = 'access-other'
      ..refreshStatus = 503;

    final Object error = await container
        .read(authRepositoryProvider)
        .me()
        .then<Object>((_) => 'no error', onError: (Object e) => e);

    expect(isNetworkFailure(error), isTrue);
    expect(container.read(sessionEndProvider), isNull);
  });
}

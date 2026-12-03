import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/auth/auth_controller.dart';
import 'package:opentrpg_core/core/auth/auth_repository.dart';
import 'package:opentrpg_core/core/auth/auth_state.dart';
import 'package:opentrpg_core/core/network/api_client.dart';

import 'helpers/auth_server_fake.dart';
import 'helpers/fakes.dart';

FakeTokenStorage _storage({required String access, required Duration expiresIn}) =>
    FakeTokenStorage()
      ..access = access
      ..refresh = 'refresh-0'
      ..expiry = DateTime.now().toUtc().add(expiresIn);

void main() {
  test('an expired access token is renewed through the app client and the call retried', () async {
    final server = FakeAuthServer();
    final storage = _storage(access: 'access-expired', expiresIn: const Duration(hours: 1));
    final container = await authServerContainer(server, storage);
    addTearDown(container.dispose);

    final result = await container
        .read(apiClientProvider)
        .getCached('/api/v1/campaigns', parse: (json) => json);

    expect(result.isStale, isFalse);
    expect(server.refreshCalls, 1);
    expect(storage.access, 'access-r1');
    expect(storage.refresh, 'refresh-r1');
    expect(server.requests.last.headers['Authorization'], 'Bearer access-r1');
  });

  test('restoring a session with an expired token signs in after renewing it', () async {
    final server = FakeAuthServer();
    final storage = _storage(access: 'access-expired', expiresIn: const Duration(hours: 1));
    final container = await authServerContainer(server, storage);
    addTearDown(container.dispose);

    expect(container.read(authControllerProvider), isA<AuthSignedIn>());
    expect(server.refreshCalls, 1);
  });

  test('a token about to expire is renewed before the request is sent', () async {
    final server = FakeAuthServer(valid: 'access-soon');
    final storage = _storage(access: 'access-soon', expiresIn: const Duration(seconds: 20));
    final container = await authServerContainer(server, storage);
    addTearDown(container.dispose);
    await container.read(authRepositoryProvider).me();

    expect(server.requests.first.path, '/api/v1/auth/refresh');
    expect(server.refreshCalls, 1);
    expect(
      server.requests.skip(1).map((r) => r.headers['Authorization']),
      everyElement('Bearer access-r1'),
    );
  });

  test('requests in parallel share a single renewal', () async {
    final server = FakeAuthServer();
    final storage = _storage(access: 'access-expired', expiresIn: const Duration(hours: 1));
    final container = await authServerContainer(server, storage);
    addTearDown(container.dispose);
    final client = container.read(apiClientProvider);
    server.valid = 'access-rotated-elsewhere';

    await Future.wait([
      for (final path in ['/api/v1/campaigns', '/api/v1/library', '/api/v1/auth/me'])
        client.dio.get<Object?>(path),
    ]);

    expect(server.refreshCalls, 2);
  });
}

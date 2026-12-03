import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/auth/auth_controller.dart';
import 'package:opentrpg_core/core/auth/auth_repository.dart';
import 'package:opentrpg_core/core/auth/auth_state.dart';
import 'package:opentrpg_core/core/auth/token_storage.dart';
import 'package:opentrpg_core/core/server/server_config.dart';
import 'package:opentrpg_core/core/server/server_config_controller.dart';
import 'package:opentrpg_core/core/server/server_config_repository.dart';
import 'package:opentrpg_core/core/server/server_url.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fakes.dart';
import 'helpers/server_config_helpers.dart';

void main() {
  group('ServerConfigRepository', () {
    test('uses the default value only if nothing is saved and persists the changes', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repository = ServerConfigRepository(
        prefs,
        defaultBaseUrl: 'http://default.example.com',
      );

      expect(repository.load().baseUrl, 'http://default.example.com');

      await repository.save(
        ServerConfig(
          baseUrl: '',
          recentUrls: ['http://a'],
          trustedFingerprints: {'trpg.example.com': fingerprint},
        ),
      );
      final loaded = ServerConfigRepository(
        prefs,
        defaultBaseUrl: 'http://default.example.com',
      ).load();
      expect(
        loaded.baseUrl,
        isEmpty,
        reason: 'a saved empty value is not overwritten by the default',
      );
      expect(loaded.recentUrls, ['http://a']);
      expect(loaded.trustedFingerprints, {'trpg.example.com': fingerprint});
      expect(prefs.getString('server.baseUrl'), '');
    });
  });

  group('ServerConfigController', () {
    late FakeTokenStorage storage;
    late FakeAuthRepository authRepository;
    late FakeServerConfigRepository configRepository;
    late ProviderContainer container;

    setUp(() {
      storage = FakeTokenStorage();
      authRepository = FakeAuthRepository(storage: storage, loginUser: makeUser());
      configRepository = FakeServerConfigRepository(
        ServerConfig(baseUrl: 'http://old.example.com'),
      );
      container = ProviderContainer(
        overrides: [
          tokenStorageProvider.overrideWithValue(storage),
          authRepositoryProvider.overrideWithValue(authRepository),
          serverConfigRepositoryProvider.overrideWithValue(configRepository),
        ],
      );
      addTearDown(container.dispose);
    });

    Future<void> signIn() async {
      container.read(authControllerProvider);
      await Future<void>.delayed(Duration.zero);
      await container.read(authControllerProvider.notifier).login('user@example.com', 'x');
      expect(container.read(authControllerProvider), isA<AuthSignedIn>());
      expect(storage.refresh, isNotNull);
    }

    test('changing server leaves the session signedOut and clears the tokens without calling the server', () async {
      await signIn();

      await container.read(serverConfigProvider.notifier).setBaseUrl('10.8.0.1:8080/');

      expect(container.read(authControllerProvider), isA<AuthSignedOut>());
      expect(storage.access, isNull);
      expect(storage.refresh, isNull);
      expect(authRepository.logoutCalls, 0);
      expect(container.read(serverConfigProvider).baseUrl, 'http://10.8.0.1:8080');
      expect(configRepository.stored.baseUrl, 'http://10.8.0.1:8080');
    });

    test('saving the same URL does not sign out', () async {
      await signIn();

      await container.read(serverConfigProvider.notifier).setBaseUrl('http://old.example.com/');

      expect(container.read(authControllerProvider), isA<AuthSignedIn>());
      expect(storage.refresh, isNotNull);
    });

    test('an invalid URL throws ServerUrlException and changes nothing', () async {
      await signIn();

      await expectLater(
        container.read(serverConfigProvider.notifier).setBaseUrl('hola mundo'),
        throwsA(isA<ServerUrlException>()),
      );
      expect(container.read(authControllerProvider), isA<AuthSignedIn>());
      expect(container.read(serverConfigProvider).baseUrl, 'http://old.example.com');
    });

    test('recent entries update on saving and can be removed', () async {
      final notifier = container.read(serverConfigProvider.notifier);
      for (var i = 1; i <= 6; i++) {
        await notifier.setBaseUrl('http://s$i.example.com');
      }
      await notifier.setBaseUrl('http://s4.example.com');

      final recents = container.read(serverConfigProvider).recentUrls;
      expect(recents.first, 'http://s4.example.com');
      expect(recents.length, 5);
      expect(recents.toSet().length, 5);

      await notifier.removeRecent('http://s4.example.com');
      expect(
        container.read(serverConfigProvider).recentUrls,
        isNot(contains('http://s4.example.com')),
      );
      expect(configRepository.stored.recentUrls.length, 4);
    });

    test('trustFingerprint and untrust pin and remove the fingerprint per host', () async {
      final notifier = container.read(serverConfigProvider.notifier);
      await notifier.trustFingerprint('TRPG.Example.com', fingerprint);
      expect(container.read(serverConfigProvider).trustedFingerprints, {
        'trpg.example.com': fingerprint,
      });

      await notifier.untrust('trpg.example.com');
      expect(container.read(serverConfigProvider).trustedFingerprints, isEmpty);
    });

    test('clear forgets the server and signs out', () async {
      await signIn();

      await container.read(serverConfigProvider.notifier).clear();

      expect(container.read(serverConfigProvider).isConfigured, isFalse);
      expect(container.read(authControllerProvider), isA<AuthSignedOut>());
      expect(storage.refresh, isNull);
    });
  });
}

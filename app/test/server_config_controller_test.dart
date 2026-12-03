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
    test('usa el valor por defecto solo si no hay nada guardado y persiste los cambios', () async {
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
      expect(loaded.baseUrl, isEmpty, reason: 'un valor vacío guardado no se pisa con el defecto');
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

    test(
      'cambiar de servidor deja la sesión en signedOut y limpia los tokens sin llamar al servidor',
      () async {
        await signIn();

        await container.read(serverConfigProvider.notifier).setBaseUrl('10.8.0.1:8080/');

        expect(container.read(authControllerProvider), isA<AuthSignedOut>());
        expect(storage.access, isNull);
        expect(storage.refresh, isNull);
        expect(authRepository.logoutCalls, 0);
        expect(container.read(serverConfigProvider).baseUrl, 'http://10.8.0.1:8080');
        expect(configRepository.stored.baseUrl, 'http://10.8.0.1:8080');
      },
    );

    test('guardar la misma URL no cierra la sesión', () async {
      await signIn();

      await container.read(serverConfigProvider.notifier).setBaseUrl('http://old.example.com/');

      expect(container.read(authControllerProvider), isA<AuthSignedIn>());
      expect(storage.refresh, isNotNull);
    });

    test('una URL inválida lanza ServerUrlException y no cambia nada', () async {
      await signIn();

      await expectLater(
        container.read(serverConfigProvider.notifier).setBaseUrl('hola mundo'),
        throwsA(isA<ServerUrlException>()),
      );
      expect(container.read(authControllerProvider), isA<AuthSignedIn>());
      expect(container.read(serverConfigProvider).baseUrl, 'http://old.example.com');
    });

    test('las recientes se actualizan al guardar y se pueden quitar', () async {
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

    test('trustFingerprint y untrust fijan y retiran la huella por host', () async {
      final notifier = container.read(serverConfigProvider.notifier);
      await notifier.trustFingerprint('TRPG.Example.com', fingerprint);
      expect(container.read(serverConfigProvider).trustedFingerprints, {
        'trpg.example.com': fingerprint,
      });

      await notifier.untrust('trpg.example.com');
      expect(container.read(serverConfigProvider).trustedFingerprints, isEmpty);
    });

    test('clear olvida el servidor y cierra la sesión', () async {
      await signIn();

      await container.read(serverConfigProvider.notifier).clear();

      expect(container.read(serverConfigProvider).isConfigured, isFalse);
      expect(container.read(authControllerProvider), isA<AuthSignedOut>());
      expect(storage.refresh, isNull);
    });
  });
}

import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/auth/auth_controller.dart';
import 'package:opentrpg_core/core/auth/auth_repository.dart';
import 'package:opentrpg_core/core/auth/auth_state.dart';
import 'package:opentrpg_core/core/auth/device_language.dart';
import 'package:opentrpg_core/core/auth/token_storage.dart';
import 'package:opentrpg_core/core/storage/local_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fakes.dart';
import 'helpers/offline_helpers.dart';

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  ProviderContainer open(FakeAuthRepository repository, {String? device = 'es-AR'}) {
    final container = ProviderContainer(
      overrides: [
        tokenStorageProvider.overrideWithValue(repository.storage),
        authRepositoryProvider.overrideWithValue(repository),
        localPreferencesProvider.overrideWithValue(prefs),
        deviceLanguageProvider.overrideWithValue(device),
      ],
    );
    addTearDown(container.dispose);
    container.listen(authControllerProvider, (_, _) {});
    return container;
  }

  test('login sends the device language when it differs from the stored one', () async {
    final repository = FakeAuthRepository(
      storage: FakeTokenStorage(),
      loginUser: makeUser(language: 'es'),
    );
    final container = open(repository);
    await offlineSettle();

    await container.read(authControllerProvider.notifier).login('user@example.com', 'secret');
    await offlineSettle();

    expect(repository.languageUpdates, ['es-AR']);
    final state = container.read(authControllerProvider) as AuthSignedIn;
    expect(state.user.language, 'es-AR');
  });

  test('a restored session with the same language sends nothing', () async {
    final storage = FakeTokenStorage()..refresh = 'refresh-1';
    final repository = FakeAuthRepository(
      storage: storage,
      meUser: makeUser(language: 'es-AR'),
    );
    open(repository);
    await offlineSettle();

    expect(repository.meCalls, 1);
    expect(repository.languageUpdates, isEmpty);
  });

  test('a failed language update stays silent and keeps the session', () async {
    final storage = FakeTokenStorage()..refresh = 'refresh-1';
    final repository = FakeAuthRepository(storage: storage, meUser: makeUser())
      ..languageError = dioError(500);
    final container = open(repository, device: 'en');
    await offlineSettle();

    final state = container.read(authControllerProvider) as AuthSignedIn;
    expect(state.user.language, isNull);
  });

  test('the device tag keeps language and region and drops what the server rejects', () {
    expect(deviceLanguageTag(const [Locale('es', 'AR'), Locale('en')]), 'es-AR');
    expect(deviceLanguageTag(const [Locale('en')]), 'en');
    expect(deviceLanguageTag(const [Locale('es', '419')]), 'es');
    expect(deviceLanguageTag(const []), isNull);
  });
}

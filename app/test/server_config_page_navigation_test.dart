import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg/app.dart';
import 'package:opentrpg_core/core/auth/auth_repository.dart';
import 'package:opentrpg_core/core/auth/token_storage.dart';
import 'package:opentrpg_core/core/server/server_config.dart';
import 'package:opentrpg_core/core/server/server_config_repository.dart';

import 'helpers/app_pump.dart';
import 'helpers/fakes.dart';
import 'helpers/server_config_helpers.dart';

void main() {
  group('ServerPage', () {
    testWidgets('muestra cuántos certificados de usuario se reconocen', (tester) async {
      await pumpServerApp(tester, config: FakeServerConfigRepository());
      expect(find.text('Certificados de usuario reconocidos: 0'), findsOneWidget);
    });

    testWidgets('guardar y continuar guarda la URL y lleva al login', (tester) async {
      final config = FakeServerConfigRepository();
      await pumpServerApp(tester, config: config);

      await tester.enterText(find.byKey(const Key('server-url')), 'dnd.example.com');
      await tester.tap(find.byKey(const Key('server-save')));
      await tester.pumpAndSettle();

      expect(config.stored.baseUrl, 'http://dnd.example.com');
      expect(config.stored.recentUrls, ['http://dnd.example.com']);
      expect(find.text('Sign in'), findsOneWidget);
    });

    testWidgets('la lista de recientes selecciona al tocar y borra al deslizar', (tester) async {
      final config = FakeServerConfigRepository(
        ServerConfig(
          baseUrl: 'http://a.example.com',
          recentUrls: ['http://a.example.com', 'http://b.example.com'],
        ),
      );
      await pumpServerApp(tester, config: config);
      await tester.tap(find.byKey(const Key('login-change-server')));
      await tester.pumpAndSettle();

      expect(find.text('Servidores recientes'), findsOneWidget);

      final recentB = find.byKey(const Key('server-recent-http://b.example.com'));
      await tester.tap(recentB);
      await tester.pumpAndSettle();
      final field = tester.widget<TextFormField>(find.byKey(const Key('server-url')));
      expect(field.controller!.text, 'http://b.example.com');

      await tester.drag(recentB, const Offset(-600, 0));
      await tester.pumpAndSettle();
      expect(recentB, findsNothing);
      expect(config.stored.recentUrls, ['http://a.example.com']);
    });

    testWidgets('cambiar de servidor desde el inicio cierra la sesión y lleva al login', (
      tester,
    ) async {
      final storage = FakeTokenStorage();
      final config = FakeServerConfigRepository(ServerConfig(baseUrl: 'http://a.example.com'));
      final repository = FakeAuthRepository(storage: storage, loginUser: makeUser());
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            serverConfigRepositoryProvider.overrideWithValue(config),
            tokenStorageProvider.overrideWithValue(storage),
            authRepositoryProvider.overrideWithValue(repository),
            fakeServerInfoOverride,
            fakeCampaignsOverride,
          ],
          child: const OpenTrpgApp(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('login-email')), 'user@example.com');
      await tester.enterText(find.byKey(const Key('login-password')), 'change-me-123');
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('home-page')), findsOneWidget);

      await tester.tap(find.byKey(const Key('nav-profile')));
      await tester.pumpAndSettle();
      await revealProfileItem(tester, find.byKey(const Key('home-server')));
      await tester.tap(find.byKey(const Key('home-server')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('server-url')), 'http://b.example.com');
      await tester.tap(find.byKey(const Key('server-save')));
      await tester.pumpAndSettle();

      expect(find.text('Sign in'), findsOneWidget);
      expect(storage.refresh, isNull);
      expect(repository.logoutCalls, 0);
      expect(config.stored.baseUrl, 'http://b.example.com');
    });
  });
}

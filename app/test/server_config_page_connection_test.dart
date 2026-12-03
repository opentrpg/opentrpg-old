import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/server/server_config.dart';
import 'package:opentrpg_core/core/server/server_probe.dart';

import 'helpers/fakes.dart';
import 'helpers/server_config_helpers.dart';

void main() {
  group('ServerPage', () {
    testWidgets('sin URL guardada la app arranca en la pantalla de servidor', (tester) async {
      await pumpServerApp(tester, config: FakeServerConfigRepository());

      expect(find.byKey(const Key('server-url')), findsOneWidget);
      expect(find.text('Probar conexión'), findsOneWidget);
      expect(find.text('Sign in'), findsNothing);
    });

    testWidgets('con URL guardada la app arranca en el login y ofrece cambiar de servidor', (
      tester,
    ) async {
      await pumpServerApp(
        tester,
        config: FakeServerConfigRepository(ServerConfig(baseUrl: testServerUrl)),
      );

      expect(find.text('Sign in'), findsOneWidget);
      expect(find.text('Change server · $testServerUrl'), findsOneWidget);

      await tester.tap(find.byKey(const Key('login-change-server')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('server-url')), findsOneWidget);
      final field = tester.widget<TextFormField>(find.byKey(const Key('server-url')));
      expect(field.controller!.text, testServerUrl);
    });

    testWidgets('probar conexión muestra el nombre y la versión del servidor', (tester) async {
      final config = FakeServerConfigRepository();
      final probe = await pumpServerApp(tester, config: config);

      await tester.enterText(find.byKey(const Key('server-url')), '192.168.1.50:8080/');
      await tester.tap(find.byKey(const Key('server-test')));
      await tester.pumpAndSettle();

      expect(find.text('Conectado a Taberna v1.2.3'), findsOneWidget);
      expect(probe.calls.single.url, 'http://192.168.1.50:8080');
    });

    testWidgets('una URL inválida muestra el error del campo y no prueba', (tester) async {
      final probe = await pumpServerApp(tester, config: FakeServerConfigRepository());

      await tester.enterText(find.byKey(const Key('server-url')), 'hola mundo');
      await tester.tap(find.byKey(const Key('server-test')));
      await tester.pumpAndSettle();

      expect(find.text('La dirección no puede contener espacios.'), findsOneWidget);
      expect(probe.calls, isEmpty);
    });

    testWidgets('un error del servidor se muestra en español', (tester) async {
      final probe = FakeServerProbe(
        failure: const ServerProbeException(ServerProbeFailure.notAServer),
      );
      await pumpServerApp(tester, config: FakeServerConfigRepository(), probe: probe);

      await tester.enterText(find.byKey(const Key('server-url')), 'dnd.example.com');
      await tester.tap(find.byKey(const Key('server-test')));
      await tester.pumpAndSettle();

      expect(find.text('No parece un servidor de OpenTRPG.'), findsOneWidget);
      expect(find.byKey(const Key('server-trust')), findsNothing);
    });

    testWidgets('error de certificado: muestra la huella y confiar la fija y reintenta', (
      tester,
    ) async {
      final config = FakeServerConfigRepository();
      final probe = FakeServerProbe(
        result: const ServerProbeResult(name: 'Taberna', version: '1.2.3'),
        failure: const ServerProbeException(
          ServerProbeFailure.certificate,
          fingerprint: fingerprint,
        ),
      );
      await pumpServerApp(tester, config: config, probe: probe);

      await tester.enterText(find.byKey(const Key('server-url')), 'https://dnd.example.com');
      await tester.tap(find.byKey(const Key('server-test')));
      await tester.pumpAndSettle();

      expect(find.text('El certificado del servidor no es de confianza.'), findsOneWidget);
      expect(find.text(fingerprint), findsOneWidget);
      expect(find.byKey(const Key('server-ca-hint')), findsOneWidget);
      expect(find.textContaining('Credenciales de usuario'), findsOneWidget);

      await tester.ensureVisible(find.byKey(const Key('server-trust')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('server-trust')));
      await tester.pumpAndSettle();

      expect(config.stored.trustedFingerprints, {'dnd.example.com': fingerprint});
      expect(probe.calls.last.pinned, fingerprint);
      expect(find.text('Conectado a Taberna v1.2.3'), findsOneWidget);
    });
  });
}

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/server/server_config.dart';
import 'package:opentrpg_core/core/server/server_probe.dart';

import 'helpers/fakes.dart';
import 'helpers/server_config_helpers.dart';

void main() {
  group('ServerPage', () {
    testWidgets('without a saved URL the app starts on the server screen', (tester) async {
      await pumpServerApp(tester, config: FakeServerConfigRepository());

      expect(find.byKey(const Key('server-url')), findsOneWidget);
      expect(find.text('Test connection'), findsOneWidget);
      expect(find.text('Sign in'), findsNothing);
    });

    testWidgets('with a saved URL the app starts at the login and offers to change server', (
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

    testWidgets('testing the connection shows the server name and version', (tester) async {
      final config = FakeServerConfigRepository();
      final probe = await pumpServerApp(tester, config: config);

      await tester.enterText(find.byKey(const Key('server-url')), '192.168.1.50:8080/');
      await tester.tap(find.byKey(const Key('server-test')));
      await tester.pumpAndSettle();

      expect(find.text('Connected to Taberna v1.2.3'), findsOneWidget);
      expect(probe.calls.single.url, 'http://192.168.1.50:8080');
    });

    testWidgets('an invalid URL shows the field error and does not test', (tester) async {
      final probe = await pumpServerApp(tester, config: FakeServerConfigRepository());

      await tester.enterText(find.byKey(const Key('server-url')), 'hola mundo');
      await tester.tap(find.byKey(const Key('server-test')));
      await tester.pumpAndSettle();

      expect(find.text('The address cannot contain spaces.'), findsOneWidget);
      expect(probe.calls, isEmpty);
    });

    testWidgets('a server error is shown as a localized message', (tester) async {
      final probe = FakeServerProbe(
        failure: const ServerProbeException(ServerProbeFailure.notAServer),
      );
      await pumpServerApp(tester, config: FakeServerConfigRepository(), probe: probe);

      await tester.enterText(find.byKey(const Key('server-url')), 'trpg.example.com');
      await tester.tap(find.byKey(const Key('server-test')));
      await tester.pumpAndSettle();

      expect(find.text('This does not look like an OpenTRPG server.'), findsOneWidget);
      expect(find.byKey(const Key('server-trust')), findsNothing);
    });

    testWidgets('certificate error: shows the fingerprint and trusting pins it and retries', (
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

      await tester.enterText(find.byKey(const Key('server-url')), 'https://trpg.example.com');
      await tester.tap(find.byKey(const Key('server-test')));
      await tester.pumpAndSettle();

      expect(find.text('The server certificate is not trusted.'), findsOneWidget);
      expect(find.text(fingerprint), findsOneWidget);
      expect(find.byKey(const Key('server-ca-hint')), findsOneWidget);
      expect(find.textContaining('User credentials'), findsOneWidget);

      await tester.ensureVisible(find.byKey(const Key('server-trust')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('server-trust')));
      await tester.pumpAndSettle();

      expect(config.stored.trustedFingerprints, {'trpg.example.com': fingerprint});
      expect(probe.calls.last.pinned, fingerprint);
      expect(find.text('Connected to Taberna v1.2.3'), findsOneWidget);
    });
  });
}

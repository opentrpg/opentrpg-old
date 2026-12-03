import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/network/connectivity.dart';
import 'package:opentrpg_core/core/realtime/connection_diagnostics.dart';

import 'helpers/app_pump.dart';
import 'helpers/arrow_text.dart';
import 'helpers/connection_diagnostics_helpers.dart';
import 'helpers/fake_realtime_hub.dart';

Future<void> _pump(WidgetTester tester, ConnectionDiagnostics diagnostics) async {
  await pumpRealApp(
    tester,
    location: '/server',
    fakes: AppFakes(),
    realtime: FakeRealtimeHub(),
    overrides: [diagnosticsProvider.overrideWithValue(diagnostics)],
  );
}

Future<void> _diagnose(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(const Key('server-diagnose')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('server-diagnose')));
  await tester.pumpAndSettle();
}

void main() {
  group('Server · Diagnose connection', () {
    testWidgets('shows one line per step with its icon', (tester) async {
      await _pump(tester, diagnosticsWith(hub: diagOk('ServerSentEvents')));
      await _diagnose(tester);

      for (final step in DiagnosticStep.values) {
        expect(find.byKey(Key('diagnose-step-${step.name}')), findsOneWidget, reason: step.name);
      }
      expect(find.byKey(const Key('diagnose-icon-health-ok')), findsOneWidget);
      expect(find.byKey(const Key('diagnose-icon-negotiate-ok')), findsOneWidget);
      expect(find.text('ServerSentEvents'), findsOneWidget);
      expect(find.byKey(const Key('diagnose-cause-hub')), findsOneWidget);
      expect(find.textContaining('it works, but slower'), findsOneWidget);
    });

    testWidgets('the hub step names the transport of the live connection on one line', (
      tester,
    ) async {
      await _pump(tester, diagnosticsWith(liveTransport: () async => 'LongPolling'));
      await _diagnose(tester);

      expect(
        find.descendant(
          of: find.byKey(const Key('diagnose-step-hub')),
          matching: find.text('In use by the campaign: LongPolling'),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('diagnose-live-hub')), findsOneWidget);
    });

    testWidgets('without a live connection there is no transport line', (tester) async {
      await _pump(tester, diagnosticsWith(liveTransport: () async => throw StateError('down')));
      await _diagnose(tester);

      expect(find.byKey(const Key('diagnose-step-hub')), findsOneWidget);
      expect(find.byKey(const Key('diagnose-live-hub')), findsNothing);
    });

    testWidgets('step 3 with 404 shows in red with the proxy hint', (tester) async {
      await _pump(tester, diagnosticsWith(negotiate: diagFail(diagHttp(404))));
      await _diagnose(tester);

      expect(find.byKey(const Key('diagnose-icon-negotiate-failed')), findsOneWidget);
      expect(find.text('HTTP 404'), findsOneWidget);
      expect(find.byKey(const Key('diagnose-cause-negotiate')), findsOneWidget);
      expect(find.textContaining('proxy does not forward /hubs/'), findsOneWidget);
    });

    testWidgets('shows the current network and which IP the server resolves to now', (
      tester,
    ) async {
      await _pump(
        tester,
        diagnosticsWith(
          network: () async => const NetworkReport(
            network: NetworkInterfaces({NetworkKind.mobile}),
            host: 'trpg.example.com',
            addresses: ['192.168.1.20'],
          ),
        ),
      );
      await _diagnose(tester);

      expect(find.byKey(const Key('diagnose-network')), findsOneWidget);
      expect(find.text('Current network: mobile data'), findsOneWidget);
      expect(findArrowText('trpg.example.com → 192.168.1.20'), findsOneWidget);
      expect(find.byKey(const Key('diagnose-network-hint')), findsOneWidget);
    });
  });
}

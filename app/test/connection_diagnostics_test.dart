import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/realtime/connection_diagnostics.dart';
import 'package:opentrpg_core/l10n/core_localizations.dart';

import 'helpers/connection_diagnostics_helpers.dart';

void main() {
  late CoreLocalizations l10n;

  setUpAll(() async => l10n = await loadEnglish());

  group('ConnectionDiagnostics', () {
    test('all good: four correct steps in order and no warnings', () async {
      final progress = <int>[];
      final results = await diagnosticsWith().run(l10n, onProgress: (r) => progress.add(r.length));

      expect([for (final r in results) r.step], DiagnosticStep.values);
      expect(results.every((r) => r.ok), isTrue);
      expect(results.every((r) => r.cause == null), isTrue);
      expect(results[2].detail, contains('WebSockets'));
      expect(results[3].detail, 'WebSockets');
      expect(progress, [1, 2, 3, 4]);
    });

    test('step 3 with 404: shows the code and the proxy hint', () async {
      final results = await diagnosticsWith(negotiate: diagFail(diagHttp(404))).run(l10n);

      final negotiate = results[2];
      expect(negotiate.outcome, DiagnosticOutcome.failed);
      expect(negotiate.detail, 'HTTP 404');
      expect(negotiate.cause, contains('proxy does not forward /hubs/'));
      expect(results[0].ok, isTrue);
      expect(results[3].ok, isTrue);
    });

    test('if the transport is not WebSockets it warns that the proxy is slower', () async {
      final results = await diagnosticsWith(hub: diagOk('LongPolling')).run(l10n);

      expect(results[3].ok, isTrue);
      expect(results[3].detail, 'LongPolling');
      expect(results[3].cause, l10n.diagnosticsProxyHint);
      expect(l10n.diagnosticsProxyHint, contains('Upgrade/Connection'));
    });

    test('without a session it skips steps 2 to 4 and explains it', () async {
      final results = await diagnosticsWith(signedIn: false).run(l10n);

      expect(results.length, 4);
      expect(results[0].ok, isTrue);
      for (final r in results.skip(1)) {
        expect(r.outcome, DiagnosticOutcome.skipped);
      }
      expect(results[1].detail, 'Sign in to run steps 2-4');
    });

    test('an unreachable server failure summarizes the exception and suggests the cause', () async {
      final results = await diagnosticsWith(
        health: diagFail(
          DioException(
            requestOptions: RequestOptions(path: '/health'),
            type: DioExceptionType.connectionTimeout,
          ),
        ),
        session: diagFail(diagHttp(401)),
        hub: diagFail(StateError('boom\nlínea larga')),
      ).run(l10n);

      expect(results[0].detail, 'Timed out');
      expect(results[0].cause, contains('not reachable'));
      expect(results[1].detail, 'HTTP 401');
      expect(results[1].cause, contains('session expired'));
      expect(results[3].detail, 'Bad state: boom');
      expect(results[3].cause, contains('Upgrade/Connection'));
    });
  });
}

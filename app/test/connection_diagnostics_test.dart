import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/realtime/connection_diagnostics.dart';
import 'package:opentrpg_core/l10n/core_localizations.dart';

import 'helpers/connection_diagnostics_helpers.dart';

void main() {
  late CoreLocalizations l10n;

  setUpAll(() async => l10n = await loadEnglish());

  group('ConnectionDiagnostics', () {
    test('todo bien: cuatro pasos correctos en orden y sin avisos', () async {
      final progress = <int>[];
      final results = await diagnosticsWith().run(l10n, onProgress: (r) => progress.add(r.length));

      expect([for (final r in results) r.step], DiagnosticStep.values);
      expect(results.every((r) => r.ok), isTrue);
      expect(results.every((r) => r.cause == null), isTrue);
      expect(results[2].detail, contains('WebSockets'));
      expect(results[3].detail, 'WebSockets');
      expect(progress, [1, 2, 3, 4]);
    });

    test('el paso 3 con 404: muestra el código y la pista del proxy', () async {
      final results = await diagnosticsWith(negotiate: diagFail(diagHttp(404))).run(l10n);

      final negotiate = results[2];
      expect(negotiate.outcome, DiagnosticOutcome.failed);
      expect(negotiate.detail, 'HTTP 404');
      expect(negotiate.cause, contains('proxy does not forward /hubs/'));
      expect(results[0].ok, isTrue);
      expect(results[3].ok, isTrue);
    });

    test('si el transporte no es WebSockets avisa de que el proxy va más lento', () async {
      final results = await diagnosticsWith(hub: diagOk('LongPolling')).run(l10n);

      expect(results[3].ok, isTrue);
      expect(results[3].detail, 'LongPolling');
      expect(results[3].cause, l10n.diagnosticsProxyHint);
      expect(l10n.diagnosticsProxyHint, contains('Upgrade/Connection'));
    });

    test('sin sesión salta los pasos 2 a 4 y lo explica', () async {
      final results = await diagnosticsWith(signedIn: false).run(l10n);

      expect(results.length, 4);
      expect(results[0].ok, isTrue);
      for (final r in results.skip(1)) {
        expect(r.outcome, DiagnosticOutcome.skipped);
      }
      expect(results[1].detail, 'Sign in to run steps 2-4');
    });

    test('un fallo del servidor inalcanzable resume la excepción y propone la causa', () async {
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

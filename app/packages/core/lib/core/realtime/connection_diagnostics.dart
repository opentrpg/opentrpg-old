import 'package:dio/dio.dart';

import '../../l10n/core_localizations.dart';
import 'diagnostic_models.dart';
import 'network_report.dart';

export 'diagnostic_models.dart';
export 'diagnostics_provider.dart';
export 'network_report.dart';

typedef DiagnosticAction = Future<String> Function(CoreLocalizations l10n);

class ConnectionDiagnostics {
  const ConnectionDiagnostics({
    required this.health,
    required this.session,
    required this.negotiate,
    required this.hub,
    required this.isSignedIn,
    this.network,
    this.liveTransport,
  });

  final DiagnosticAction health;
  final DiagnosticAction session;
  final DiagnosticAction negotiate;
  final DiagnosticAction hub;
  final bool Function() isSignedIn;
  final Future<NetworkReport> Function()? network;
  final Future<String?> Function()? liveTransport;

  Future<List<DiagnosticResult>> run(
    CoreLocalizations l10n, {
    void Function(List<DiagnosticResult>)? onProgress,
  }) async {
    final results = <DiagnosticResult>[];
    void add(DiagnosticResult result) {
      results.add(result);
      onProgress?.call(List.unmodifiable(results));
    }

    add(await _run(l10n, DiagnosticStep.health, health));

    if (!isSignedIn()) {
      add(
        DiagnosticResult(
          step: DiagnosticStep.session,
          outcome: DiagnosticOutcome.skipped,
          detail: l10n.diagnosticsSignInHint,
        ),
      );
      for (final step in [DiagnosticStep.negotiate, DiagnosticStep.hub]) {
        add(
          DiagnosticResult(
            step: step,
            outcome: DiagnosticOutcome.skipped,
            detail: l10n.diagnosticsSkipped,
          ),
        );
      }
      return results;
    }

    add(await _run(l10n, DiagnosticStep.session, session));
    add(await _run(l10n, DiagnosticStep.negotiate, negotiate));
    add(await _run(l10n, DiagnosticStep.hub, hub, live: await _live()));
    return results;
  }

  Future<DiagnosticResult> _run(
    CoreLocalizations l10n,
    DiagnosticStep step,
    DiagnosticAction action, {
    String? live,
  }) async {
    try {
      final detail = await action(l10n);
      final slow = step == DiagnosticStep.hub && detail != 'WebSockets';
      return DiagnosticResult(
        step: step,
        outcome: DiagnosticOutcome.ok,
        detail: detail,
        cause: slow ? l10n.diagnosticsProxyHint : null,
        live: live,
      );
    } catch (error) {
      return DiagnosticResult(
        step: step,
        outcome: DiagnosticOutcome.failed,
        detail: describeFailure(error, l10n),
        cause: probableCause(step, error, l10n),
        live: live,
      );
    }
  }

  Future<String?> _live() async {
    try {
      return await liveTransport?.call();
    } catch (_) {
      return null;
    }
  }

  static int? statusOf(Object error) {
    if (error is DiagnosticHttpError) return error.status;
    if (error is DioException) return error.response?.statusCode;
    return null;
  }

  static String describeFailure(Object error, CoreLocalizations l10n) {
    final status = statusOf(error);
    if (status != null) return 'HTTP $status';
    if (error is DioException) {
      return switch (error.type) {
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout => l10n.diagnosticsTimeout,
        DioExceptionType.badCertificate => l10n.diagnosticsBadCertificate,
        DioExceptionType.connectionError => l10n.diagnosticsCouldNotConnect,
        _ => _short('${error.error ?? error.message ?? error.type.name}'),
      };
    }
    return summary(error);
  }

  static String summary(Object error) => _short('$error');

  static String _short(String text) {
    final line = text.split('\n').first.trim();
    return line.length > 120 ? '${line.substring(0, 117)}...' : line;
  }

  static String probableCause(DiagnosticStep step, Object error, CoreLocalizations l10n) {
    final status = statusOf(error);
    return switch (step) {
      DiagnosticStep.health =>
        status == null ? l10n.diagnosticsCauseHealthUnreachable : l10n.diagnosticsCauseHealthNotApi,
      DiagnosticStep.session =>
        status == 401 ? l10n.diagnosticsCauseSessionExpired : l10n.diagnosticsCauseSessionInvalid,
      DiagnosticStep.negotiate => switch (status) {
        401 || 403 => l10n.diagnosticsCauseNegotiateToken,
        429 => l10n.diagnosticsCauseNegotiateRateLimit,
        404 || 502 || 503 || 504 => l10n.diagnosticsCauseNegotiateProxy,
        _ => l10n.diagnosticsCauseNegotiateOther,
      },
      DiagnosticStep.hub => l10n.diagnosticsCauseHub,
    };
  }
}

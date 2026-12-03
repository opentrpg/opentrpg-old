import '../../l10n/core_localizations.dart';

enum DiagnosticStep {
  health,
  session,
  negotiate,
  hub;

  String title(CoreLocalizations l10n) => switch (this) {
    health => l10n.diagnosticStepHealth,
    session => l10n.diagnosticStepSession,
    negotiate => l10n.diagnosticStepNegotiate,
    hub => l10n.diagnosticStepHub,
  };
}

enum DiagnosticOutcome { ok, failed, skipped }

class DiagnosticResult {
  const DiagnosticResult({
    required this.step,
    required this.outcome,
    required this.detail,
    this.cause,
    this.live,
  });

  final DiagnosticStep step;
  final DiagnosticOutcome outcome;
  final String detail;
  final String? cause;
  final String? live;

  bool get ok => outcome == DiagnosticOutcome.ok;
}

class DiagnosticHttpError implements Exception {
  const DiagnosticHttpError(this.status);

  final int status;

  @override
  String toString() => 'HTTP $status';
}

class DiagnosticFailure implements Exception {
  const DiagnosticFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

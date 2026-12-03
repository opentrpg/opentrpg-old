import '../../../l10n/core_localizations.dart';

enum SessionStatus {
  scheduled('Scheduled'),
  cancelled('Cancelled'),
  done('Done');

  const SessionStatus(this.apiValue);

  final String apiValue;

  String label(CoreLocalizations strings) => switch (this) {
    SessionStatus.scheduled => strings.sessionsStatusScheduled,
    SessionStatus.cancelled => strings.sessionsStatusCancelled,
    SessionStatus.done => strings.sessionsStatusDone,
  };

  static SessionStatus fromApi(String? value) => SessionStatus.values.firstWhere(
    (s) => s.apiValue == value,
    orElse: () => SessionStatus.scheduled,
  );
}

enum RsvpStatus {
  yes('Yes'),
  no('No'),
  maybe('Maybe');

  const RsvpStatus(this.apiValue);

  final String apiValue;

  String label(CoreLocalizations strings) => switch (this) {
    RsvpStatus.yes => strings.sessionsRsvpYes,
    RsvpStatus.no => strings.sessionsRsvpNo,
    RsvpStatus.maybe => strings.sessionsRsvpMaybe,
  };

  static RsvpStatus? fromApi(String? value) {
    for (final s in RsvpStatus.values) {
      if (s.apiValue == value) return s;
    }
    return null;
  }
}

enum ReminderState {
  pending,
  sent,
  failed;

  String label(CoreLocalizations strings) => switch (this) {
    ReminderState.pending => strings.sessionsReminderPending,
    ReminderState.sent => strings.sessionsReminderSent,
    ReminderState.failed => strings.sessionsReminderFailed,
  };
}

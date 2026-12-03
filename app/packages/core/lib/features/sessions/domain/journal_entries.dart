import '../../../core/ui/text_fold.dart';
import '../../../l10n/core_localizations.dart';
import '../../../l10n/device_locale.dart';
import '../data/models.dart';

class JournalEntry {
  const JournalEntry({
    required this.id,
    required this.number,
    required this.title,
    required this.localStart,
    required this.startsAt,
    required this.status,
    this.summaryMarkdown,
  });

  factory JournalEntry.fromSummary(SessionSummary s) => JournalEntry(
    id: s.id,
    number: s.number,
    title: s.title,
    localStart: s.localStart,
    startsAt: s.startsAt,
    status: s.status,
    summaryMarkdown: s.summaryMarkdown,
  );

  factory JournalEntry.fromSession(Session s) => JournalEntry(
    id: s.id,
    number: s.number,
    title: s.title,
    localStart: s.localStart,
    startsAt: s.startsAt,
    status: s.status,
    summaryMarkdown: s.summaryMarkdown,
  );

  final String id;
  final int number;
  final String title;
  final DateTime localStart;
  final DateTime startsAt;
  final SessionStatus status;
  final String? summaryMarkdown;

  bool get hasSummary => summaryMarkdown != null && summaryMarkdown!.trim().isNotEmpty;
}

List<JournalEntry> buildJournalEntries(
  List<SessionSummary> summaries, {
  List<Session>? dmSessions,
  required DateTime now,
}) {
  final entries = [for (final s in summaries) JournalEntry.fromSummary(s)];
  if (dmSessions != null) {
    final known = {for (final s in summaries) s.id};
    for (final s in dmSessions) {
      if (known.contains(s.id) || s.status == SessionStatus.cancelled) continue;
      if (s.status == SessionStatus.done || !s.startsAt.isAfter(now)) {
        entries.add(JournalEntry.fromSession(s));
      }
    }
  }
  entries.sort((a, b) {
    final byDate = b.startsAt.compareTo(a.startsAt);
    return byDate != 0 ? byDate : b.number.compareTo(a.number);
  });
  return entries;
}

List<JournalEntry> filterJournal(List<JournalEntry> entries, String query) {
  if (query.trim().isEmpty) return entries;
  final strings = lookupCoreLocalizations(deviceLocale());
  return [
    for (final e in entries)
      if (foldedContains(
        '${e.title}\n${e.summaryMarkdown ?? ''}\n${strings.sessionsNumber(e.number)}',
        query,
      ))
        e,
  ];
}

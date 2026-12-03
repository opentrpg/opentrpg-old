import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/sessions/data/models.dart';
import 'package:opentrpg_core/features/sessions/domain/journal_entries.dart';
import 'package:opentrpg_core/features/sessions/domain/sessions_format.dart';

import 'helpers/session_fakes.dart';

void main() {
  group('models and utilities', () {
    test('Session.fromJson reads the full contract', () {
      final s = Session.fromJson({
        'id': 's1',
        'number': 4,
        'campaignId': 'c1',
        'campaignName': 'La Mina Perdida',
        'title': 'Title',
        'startsAt': '2026-10-10T18:00:00+00:00',
        'startsAtLocal': '2026-10-10T20:00:00+02:00',
        'timeZoneId': 'Europe/Madrid',
        'durationMinutes': 120,
        'location': null,
        'notes': 'Note',
        'summaryMarkdown': null,
        'summaryUpdatedAt': null,
        'status': 'Cancelled',
        'myRsvp': 'Maybe',
        'rsvps': [
          {'userId': 'u1', 'displayName': 'Ann', 'status': 'Yes', 'comment': 'I am going'},
        ],
        'counts': {'yes': 1, 'no': 0, 'maybe': 2, 'pending': 3},
        'reminders': [
          {
            'offsetMinutes': 120,
            'sendAt': '2026-10-10T16:00:00Z',
            'sentAt': null,
            'failedAt': null,
          },
        ],
      });
      expect(s.number, 4);
      expect(s.status, SessionStatus.cancelled);
      expect(s.myRsvp, RsvpStatus.maybe);
      expect(s.rsvps.single.comment, 'I am going');
      expect(s.counts.pending, 3);
      expect(s.reminders!.single.state, ReminderState.pending);
      expect(s.startsAt.isUtc, isTrue);
      expect(s.localStart, DateTime(2026, 10, 10, 20));
      expect(s.hasSummary, isFalse);
      expect(s.commentOf('u1'), 'I am going');
    });

    test('SessionPatch sends only what changes and allows clearing fields', () {
      expect(
        SessionPatch(
          title: 'New',
          startsAt: DateTime.utc(2026, 10, 10, 18),
          location: const Clearable(null),
          durationMinutes: const Clearable(90),
        ).toJson(),
        {
          'title': 'New',
          'startsAt': '2026-10-10T18:00:00.000Z',
          'durationMinutes': 90,
          'location': null,
        },
      );
      expect(const SessionPatch().isEmpty, isTrue);
      expect(const SessionPatch(status: SessionStatus.done).toJson(), {'status': 'Done'});
    });

    test('zonedToUtc respects summer and winter time in Europe/Madrid', () {
      expect(
        zonedToUtc('Europe/Madrid', DateTime(2026, 10, 10, 20)),
        DateTime.utc(2026, 10, 10, 18),
      );
      expect(
        zonedToUtc('Europe/Madrid', DateTime(2026, 12, 12, 20)),
        DateTime.utc(2026, 12, 12, 19),
      );
      expect(zonedToUtc('Marte/Olympus', DateTime(2026, 10, 10, 20)), isNull);
      expect(zoneOffsetLabel('Europe/Madrid', DateTime(2026, 10, 10, 20)), 'UTC+2');
      expect(zoneOffsetLabel('Asia/Kolkata', DateTime(2026, 10, 10, 20)), 'UTC+5:30');
      expect(timeZoneName('America/Argentina/Buenos_Aires'), 'Buenos Aires');
      expect(timeZoneLabel('Europe/Madrid', DateTime(2026, 10, 10, 20)), 'Madrid (UTC+2)');
      expect(timeZoneLabel('UTC', DateTime(2026, 10, 10, 20)), 'UTC');
      expect(
        utcToWallClock('Europe/Madrid', DateTime.utc(2026, 10, 10, 18)),
        DateTime(2026, 10, 10, 20),
      );
    });

    test('formatMinutes and formatOffsetBefore', () {
      expect(formatMinutes(45), '45 min');
      expect(formatMinutes(120), '2 h');
      expect(formatMinutes(90), '1 h 30 min');
      expect(formatMinutes(1440), '24 h');
      expect(formatMinutes(4320), '3 days');
      expect(formatOffsetBefore(1440), '24 h before');
    });

    test('splitSessions separates upcoming (nearest first) and past (latest first)', () {
      final a = makeSession(id: 'a', startsAt: DateTime.utc(2026, 10, 20));
      final b = makeSession(id: 'b', startsAt: DateTime.utc(2026, 10, 8));
      final c = makeSession(id: 'c', startsAt: DateTime.utc(2026, 9, 1));
      final d = makeSession(id: 'd', startsAt: DateTime.utc(2026, 9, 15));
      final split = splitSessions([a, c, b, d], sessionsTestNow);
      expect([for (final s in split.upcoming) s.id], ['b', 'a']);
      expect([for (final s in split.past) s.id], ['d', 'c']);
    });

    test('buildJournalEntries puts the newest first and only adds to the DM the past sessions without summary', () {
      final summaries = [
        SessionSummary(
          id: 's2',
          number: 2,
          title: 'B',
          startsAt: DateTime.utc(2026, 9, 20),
          startsAtLocal: '2026-09-20T20:00:00+02:00',
          status: SessionStatus.done,
          summaryMarkdown: 'text',
        ),
      ];
      final missing = makeSession(id: 's1', number: 1, startsAt: DateTime.utc(2026, 9, 6));
      final future = makeSession(id: 's3', number: 3, startsAt: DateTime.utc(2026, 11, 1));
      final cancelled = makeSession(
        id: 's4',
        number: 4,
        startsAt: DateTime.utc(2026, 9, 7),
        status: SessionStatus.cancelled,
      );

      final player = buildJournalEntries(summaries, now: sessionsTestNow);
      expect([for (final e in player) e.id], ['s2']);
      final dm = buildJournalEntries(
        summaries,
        dmSessions: [future, cancelled, missing],
        now: sessionsTestNow,
      );
      expect([for (final e in dm) e.id], ['s2', 's1']);
      expect(dm.last.hasSummary, isFalse);
      expect(filterJournal(dm, 'TÉXT').single.id, 's2');
      expect(filterJournal(dm, 'session 1').single.id, 's1');
    });
  });
}

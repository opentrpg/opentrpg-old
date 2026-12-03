import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/sessions/data/models.dart';
import 'package:table_calendar/table_calendar.dart';

import 'helpers/app_pump.dart';
import 'helpers/fakes.dart';
import 'helpers/session_fakes.dart';
import 'sessions_fixtures.dart';

void main() {
  group('sessions: tab', () {
    testWidgets('lists upcoming and past; only upcoming sessions show the answers', (tester) async {
      await pumpSessionsApp(
        tester,
        location: '/campaigns/c1',
        sessions: FakeSessionsRepository(sessions: [pastSession, upcomingSession]),
      );
      await openGeneralSection(tester, 'sessions');

      expect(find.byKey(const Key('sessions-upcoming-header')), findsOneWidget);
      expect(find.byKey(const Key('sessions-past-header')), findsOneWidget);
      expect(find.text('Session 3 · The Mage Tower'), findsOneWidget);
      expect(find.text('Session 2 · Crossroads'), findsOneWidget);
      expect(find.text('Sat, Oct 10, 2026 20:00'), findsOneWidget);
      expect(find.text('Marta House'), findsOneWidget);
      expect(find.text('Yes 2'), findsOneWidget);
      expect(find.text('No 1'), findsOneWidget);
      expect(find.text('Maybe 0'), findsOneWidget);
      expect(find.text('Your answer: Yes'), findsOneWidget);
      expect(find.text('Done'), findsOneWidget);
      expect(find.byKey(const Key('session-counts-s3')), findsOneWidget);
      expect(find.byKey(const Key('session-counts-s2')), findsNothing);
      expect(find.byKey(const Key('session-my-rsvp-s2')), findsNothing);
      expect(find.text('Yes 3'), findsNothing);

      final upcomingY = tester.getTopLeft(find.byKey(const Key('session-tile-s3'))).dy;
      final pastY = tester.getTopLeft(find.byKey(const Key('session-tile-s2'))).dy;
      expect(upcomingY, lessThan(pastY));
    });

    testWidgets('a player does not see "New session"', (tester) async {
      await pumpSessionsApp(
        tester,
        location: '/campaigns/c1',
        sessions: FakeSessionsRepository(sessions: [upcomingSession]),
      );
      await openGeneralSection(tester, 'sessions');

      expect(find.byKey(const Key('sessions-new')), findsNothing);
      expect(find.text('New session'), findsNothing);
    });

    testWidgets('a DM sees "New session" and opens the form', (tester) async {
      await pumpSessionsApp(tester, location: '/campaigns/c1', role: CampaignRole.dm);
      await openGeneralSection(tester, 'sessions');

      expect(find.text('No sessions scheduled.'), findsOneWidget);
      await tapSettle(tester, find.byKey(const Key('sessions-new')));
      expect(find.byKey(const Key('session-field-title')), findsOneWidget);
      expect(find.textContaining('Campaign time zone: Europe/Madrid (UTC+'), findsOneWidget);
    });

    testWidgets('the month view marks the days with a session and lists those of the chosen day', (
      tester,
    ) async {
      final inMonth = makeSession(
        id: 's9',
        number: 9,
        title: 'Day session',
        startsAt: DateTime.utc(2026, 10, 15, 17),
      );
      await pumpSessionsApp(
        tester,
        location: '/campaigns/c1',
        sessions: FakeSessionsRepository(sessions: [inMonth]),
      );
      await openGeneralSection(tester, 'sessions');
      await tapSettle(tester, find.byKey(const Key('sessions-view-calendar')));

      final calendar = tester.widget<TableCalendar<Session>>(
        find.byKey(const Key('sessions-calendar')),
      );
      expect(calendar.eventLoader!(DateTime.utc(2026, 10, 15)), hasLength(1));
      expect(calendar.eventLoader!(DateTime.utc(2026, 10, 16)), isEmpty);

      await tester.tap(find.text('15'));
      await tester.pumpAndSettle();
      expect(find.text('Session 9 · Day session'), findsOneWidget);

      await tester.tap(find.byKey(const Key('sessions-view-list')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('sessions-calendar')), findsNothing);
    });

    testWidgets('a network error shows the message and allows retrying', (tester) async {
      final fake = FakeSessionsRepository(sessions: [upcomingSession])..error = dioError(null);
      await pumpSessionsApp(tester, location: '/campaigns/c1', sessions: fake);
      await openGeneralSection(tester, 'sessions');

      expect(find.text('Could not connect to the server. Check your connection.'), findsOneWidget);
      fake.error = null;
      await tapSettle(tester, find.text('Retry'));
      expect(find.text('Session 3 · The Mage Tower'), findsOneWidget);
    });
  });
}

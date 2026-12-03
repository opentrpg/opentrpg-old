import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/sessions/data/models.dart';

import 'helpers/session_fakes.dart';
import 'sessions_fixtures.dart';

void main() {
  group('sessions: DM actions', () {
    testWidgets('the DM sees the reminders with their state and sends a notice', (tester) async {
      final fake = FakeSessionsRepository(
        isDm: true,
        sessions: [
          makeSession(
            id: 's3',
            number: 3,
            reminders: [
              SessionReminder(
                offsetMinutes: 1440,
                sendAt: DateTime.utc(2026, 10, 9, 18),
                sentAt: DateTime.utc(2026, 10, 9, 18, 1),
              ),
              SessionReminder(offsetMinutes: 120, sendAt: DateTime.utc(2026, 10, 10, 16)),
              SessionReminder(
                offsetMinutes: 30,
                sendAt: DateTime.utc(2026, 10, 10, 17, 30),
                failedAt: DateTime.utc(2026, 10, 10, 17, 40),
              ),
            ],
          ),
        ],
      );
      await pumpSessionsApp(
        tester,
        location: '/campaigns/c1/sessions/s3',
        role: CampaignRole.dm,
        sessions: fake,
      );

      expect(find.text('24 h before'), findsOneWidget);
      expect(find.text('Sent'), findsOneWidget);
      expect(find.text('Pending'), findsAtLeastNWidgets(1));
      expect(find.text('Failed'), findsOneWidget);

      await tester.tap(find.byKey(const Key('session-menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('session-notify')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('notice-send')));
      await tester.pumpAndSettle();
      expect(find.text('Enter the subject.'), findsOneWidget);
      expect(fake.notices, isEmpty);

      await tester.enterText(find.byKey(const Key('notice-subject')), 'Change of venue');
      await tester.enterText(find.byKey(const Key('notice-message')), 'We play in the library.');
      await tester.tap(find.byKey(const Key('notice-send')));
      await tester.pumpAndSettle();

      expect(fake.notices.single.subject, 'Change of venue');
      expect(fake.notices.single.message, 'We play in the library.');
      expect(find.text('Notice sent to the members.'), findsOneWidget);
    });

    testWidgets('the DM starts the session once from the menu', (tester) async {
      final fake = FakeSessionsRepository(isDm: true, sessions: [makeSession(id: 's3', number: 3)]);
      await pumpSessionsApp(
        tester,
        location: '/campaigns/c1/sessions/s3',
        role: CampaignRole.dm,
        sessions: fake,
      );

      await tester.tap(find.byKey(const Key('session-menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('session-start')));
      await tester.pumpAndSettle();

      expect(fake.starts, ['s3']);
      expect(find.text('Session started.'), findsOneWidget);
      await tester.tap(find.byKey(const Key('session-menu')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('session-start')), findsNothing);
      expect(find.byKey(const Key('session-mark-done')), findsOneWidget);
    });

    testWidgets('the DM cancels and deletes the session', (tester) async {
      final fake = FakeSessionsRepository(isDm: true, sessions: [makeSession(id: 's3', number: 3)]);
      await pumpSessionsApp(
        tester,
        location: '/campaigns/c1/sessions/s3',
        role: CampaignRole.dm,
        sessions: fake,
      );

      await tester.tap(find.byKey(const Key('session-menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('session-cancel')));
      await tester.pumpAndSettle();
      expect(fake.patches.single.patch.status, SessionStatus.cancelled);
      expect(find.text('Cancelled'), findsOneWidget);

      await tester.tap(find.byKey(const Key('session-menu')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('session-reactivate')), findsOneWidget);
      await tester.tap(find.byKey(const Key('session-delete')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-action')));
      await tester.pumpAndSettle();
      expect(fake.deleted, ['s3']);
    });
  });
}

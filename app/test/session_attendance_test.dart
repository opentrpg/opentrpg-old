import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/sessions/data/models.dart';

import 'helpers/fakes.dart';
import 'helpers/session_fakes.dart';
import 'sessions_fixtures.dart';

void main() {
  group('sessions: detail and attendance', () {
    testWidgets('answering attendance updates the chip, the counter and sends the comment', (
      tester,
    ) async {
      final fake = FakeSessionsRepository(
        sessions: [
          makeSession(
            id: 's3',
            number: 3,
            counts: const RsvpCounts(pending: 3),
            location: 'Marta House',
          ),
        ],
      );
      await pumpSessionsApp(tester, location: '/campaigns/c1/sessions/s3', sessions: fake);

      expect(find.text('No answer yet'), findsOneWidget);
      expect(find.text('Marta House'), findsOneWidget);
      ChoiceChip chip(String key) => tester.widget<ChoiceChip>(find.byKey(Key(key)));
      expect(chip('rsvp-yes').selected, isFalse);

      await tester.enterText(find.byKey(const Key('rsvp-comment')), 'I will be late');
      await tapSettle(tester, find.byKey(const Key('rsvp-maybe')));

      expect(fake.rsvpCalls.single.status, RsvpStatus.maybe);
      expect(fake.rsvpCalls.single.comment, 'I will be late');
      expect(chip('rsvp-maybe').selected, isTrue);
      expect(chip('rsvp-yes').selected, isFalse);
      expect(find.text('Your answer: Maybe'), findsOneWidget);
      expect(find.text('Maybe 1'), findsOneWidget);
      expect(find.byKey(const Key('response-u1')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('response-u1')),
          matching: find.text('I will be late'),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('pending-p2')), findsOneWidget);
      expect(find.byKey(const Key('pending-owner')), findsOneWidget);

      await tapSettle(tester, find.byKey(const Key('rsvp-yes')));
      expect(chip('rsvp-yes').selected, isTrue);
      expect(chip('rsvp-maybe').selected, isFalse);
    });

    testWidgets('a cancelled session cannot be answered', (tester) async {
      await pumpSessionsApp(
        tester,
        location: '/campaigns/c1/sessions/s3',
        sessions: FakeSessionsRepository(
          sessions: [makeSession(id: 's3', number: 3, status: SessionStatus.cancelled)],
        ),
      );

      expect(find.text('The session is cancelled.'), findsOneWidget);
      expect(tester.widget<ChoiceChip>(find.byKey(const Key('rsvp-yes'))).onSelected, isNull);
    });

    testWidgets('a 409 when answering shows "The session is cancelled."', (tester) async {
      final fake = FakeSessionsRepository(sessions: [makeSession(id: 's3', number: 3)]);
      await pumpSessionsApp(tester, location: '/campaigns/c1/sessions/s3', sessions: fake);
      fake.error = dioError(409);

      await tapSettle(tester, find.byKey(const Key('rsvp-yes')));
      expect(find.text('The session is cancelled.'), findsOneWidget);
    });

    testWidgets(
      'a player sees neither the actions menu, nor the reminders, nor the summary button',
      (tester) async {
        await pumpSessionsApp(
          tester,
          location: '/campaigns/c1/sessions/s3',
          sessions: FakeSessionsRepository(sessions: [makeSession(id: 's3', number: 3)]),
        );

        expect(find.byKey(const Key('session-menu')), findsNothing);
        expect(find.text('Email reminders'), findsNothing);
        expect(find.byKey(const Key('session-summary-edit')), findsNothing);
        expect(find.text('There is no summary of this session yet.'), findsOneWidget);
      },
    );
  });
}

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/sessions/domain/sessions_format.dart';

import 'helpers/session_fakes.dart';
import 'sessions_fixtures.dart';

void main() {
  group('sessions: form', () {
    testWidgets(
      'the DM schedules a session: the time is sent in UTC according to the campaign zone',
      (tester) async {
        final fake = FakeSessionsRepository(isDm: true);
        await pumpSessionsApp(
          tester,
          location: '/campaigns/c1/sessions/new',
          role: CampaignRole.dm,
          sessions: fake,
        );

        await tester.tap(find.byKey(const Key('session-save')));
        await tester.pumpAndSettle();
        expect(find.text('Enter a title.'), findsOneWidget);
        expect(find.byKey(const Key('session-date-error')), findsOneWidget);

        await tester.enterText(find.byKey(const Key('session-field-title')), 'Grand finale');
        await tester.enterText(find.byKey(const Key('session-field-location')), 'My house');
        await tester.enterText(find.byKey(const Key('session-field-duration')), '180');
        await tester.tap(find.byKey(const Key('session-pick-date')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('session-pick-time')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('session-save')));
        await tester.pumpAndSettle();

        final draft = fake.created.single;
        expect(draft.title, 'Grand finale');
        expect(draft.durationMinutes, 180);
        expect(draft.location, 'My house');
        final wall = utcToWallClock('Europe/Madrid', draft.startsAt);
        expect((wall.hour, wall.minute), (20, 0));
        expect(draft.startsAt.hour, isNot(20));
        expect(draft.startsAt.isUtc, isTrue);
      },
    );

    testWidgets('editing sends only the changed fields and allows clearing the place', (
      tester,
    ) async {
      final fake = FakeSessionsRepository(
        isDm: true,
        sessions: [makeSession(id: 's3', number: 3, title: 'Before', location: 'Marta House')],
      );
      await pumpSessionsApp(
        tester,
        location: '/campaigns/c1/sessions/s3/edit',
        role: CampaignRole.dm,
        sessions: fake,
      );

      expect(find.text('Before'), findsOneWidget);
      expect(find.text('Marta House'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('session-field-title')), 'After');
      await tester.enterText(find.byKey(const Key('session-field-location')), '');
      await tester.tap(find.byKey(const Key('session-save')));
      await tester.pumpAndSettle();

      final patch = fake.patches.single.patch;
      expect(patch.title, 'After');
      expect(patch.startsAt, isNull);
      expect(patch.location!.value, isNull);
      expect(patch.notes, isNull);
      expect(patch.toJson(), {'title': 'After', 'location': null});
    });
  });
}

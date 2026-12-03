import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/router/app_router.dart';

import 'helpers/fakes.dart';
import 'helpers/session_fakes.dart';
import 'sessions_fixtures.dart';

void main() {
  group('home and profile', () {
    testWidgets('the "Next session" card shows campaign, date and my answer', (tester) async {
      await pumpSessionsApp(
        tester,
        location: '/',
        sessions: FakeSessionsRepository(sessions: [upcomingSession]),
      );

      expect(find.byKey(const Key('next-session-card')), findsOneWidget);
      expect(find.text('Next session'), findsOneWidget);
      expect(find.textContaining('La Mina Perdida · Session 3 · The Mage Tower'), findsOneWidget);
      expect(find.text('Sat, Oct 10, 2026 20:00'), findsOneWidget);
      expect(find.text('Your answer: Yes'), findsOneWidget);
    });

    testWidgets('tapping the card opens the session', (tester) async {
      await pumpSessionsApp(
        tester,
        location: '/',
        sessions: FakeSessionsRepository(sessions: [upcomingSession]),
      );

      await tester.tap(find.byKey(const Key('next-session-card')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('session-title')), findsOneWidget);
      expect(find.text('The Mage Tower'), findsOneWidget);
    });

    testWidgets('without upcoming sessions there is no card', (tester) async {
      await pumpSessionsApp(
        tester,
        location: '/',
        sessions: FakeSessionsRepository(sessions: [pastSession]),
      );

      expect(find.byKey(const Key('next-session-card')), findsNothing);
    });

    testWidgets('the user menu turns the emails on and off', (tester) async {
      final auth = FakeAuthRepository(storage: FakeTokenStorage(), meUser: makeUser());
      await pumpSessionsApp(tester, location: AppRoutes.profile, authRepository: auth);

      expect(
        tester.widget<SwitchListTile>(find.byKey(const Key('home-notifications'))).value,
        isTrue,
      );

      await tester.tap(find.byKey(const Key('home-notifications')));
      await tester.pumpAndSettle();
      expect(auth.profileUpdates.single, (displayName: null, notificationsEnabled: false));

      expect(
        tester.widget<SwitchListTile>(find.byKey(const Key('home-notifications'))).value,
        isFalse,
      );
    });

    testWidgets('the user menu allows editing the name', (tester) async {
      final auth = FakeAuthRepository(storage: FakeTokenStorage(), meUser: makeUser());
      await pumpSessionsApp(tester, location: AppRoutes.profile, authRepository: auth);

      await tester.tap(find.byKey(const Key('home-edit-name')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('edit-name-field')), 'New Name');
      await tester.tap(find.byKey(const Key('edit-name-save')));
      await tester.pumpAndSettle();

      expect(auth.profileUpdates.single, (displayName: 'New Name', notificationsEnabled: null));
      expect(find.text('New Name'), findsOneWidget);
    });
  });
}

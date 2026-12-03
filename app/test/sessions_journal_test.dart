import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/sessions/data/models.dart';

import 'helpers/app_pump.dart';
import 'helpers/session_fakes.dart';
import 'sessions_fixtures.dart';

void main() {
  group('journal', () {
    testWidgets('shows the newest session first, folded, and the player cannot edit', (
      tester,
    ) async {
      await pumpSessionsApp(
        tester,
        location: '/campaigns/c1',
        sessions: FakeSessionsRepository(sessions: [pastSession, upcomingSession, oldestSession]),
      );
      await openGeneralSection(tester, 'journal');

      expect(find.text('Session 1 · The Tavern · Sep 6, 2026'), findsOneWidget);
      expect(find.text('Session 2 · Crossroads · Sep 20, 2026'), findsOneWidget);
      expect(find.textContaining('The Mage Tower'), findsNothing);
      expect(
        tester.getTopLeft(find.byKey(const Key('journal-entry-s2'))).dy,
        lessThan(tester.getTopLeft(find.byKey(const Key('journal-entry-s1'))).dy),
      );
      expect(find.text('They met at the tavern.'), findsNothing);
      expect(find.textContaining('crossed'), findsNothing);

      await expandJournal(tester, 's1');
      expect(find.text('They met at the tavern.'), findsOneWidget);
      expect(find.textContaining('crossed'), findsNothing);
      await expandJournal(tester, 's2');
      expect(find.textContaining('crossed'), findsOneWidget);
      expect(find.byKey(const Key('journal-edit-s1')), findsNothing);
      expect(find.byKey(const Key('journal-edit-s2')), findsNothing);
      expect(find.text('No summary yet'), findsNothing);

      await expandJournal(tester, 's1');
      expect(find.text('They met at the tavern.'), findsNothing);
    });

    testWidgets('a player does not see cancelled sessions in the journal', (tester) async {
      final cancelled = makeSession(
        id: 's4',
        number: 4,
        title: 'Cancelled with summary',
        startsAt: DateTime.utc(2026, 9, 27, 18),
        status: SessionStatus.cancelled,
        summary: 'Hidden text',
      );
      await pumpSessionsApp(
        tester,
        location: '/campaigns/c1',
        sessions: FakeSessionsRepository(sessions: [oldestSession, cancelled]),
      );
      await openGeneralSection(tester, 'journal');

      expect(find.textContaining('The Tavern'), findsOneWidget);
      expect(find.textContaining('Cancelled with summary'), findsNothing);
    });

    testWidgets('the search filters locally by title and by content', (tester) async {
      await pumpSessionsApp(
        tester,
        location: '/campaigns/c1',
        sessions: FakeSessionsRepository(sessions: [pastSession, oldestSession]),
      );
      await openGeneralSection(tester, 'journal');

      await tester.enterText(find.byKey(const Key('journal-search')), 'bridge');
      await tester.pumpAndSettle();
      expect(find.textContaining('Crossroads'), findsOneWidget);
      expect(find.textContaining('The Tavern'), findsNothing);

      await tester.enterText(find.byKey(const Key('journal-search')), 'zzz');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('journal-no-results')), findsOneWidget);
    });

    testWidgets('an empty journal explains it', (tester) async {
      await pumpSessionsApp(tester, location: '/campaigns/c1');
      await openGeneralSection(tester, 'journal');

      expect(find.byKey(const Key('journal-empty')), findsOneWidget);
    });

    testWidgets('the DM sees "No summary yet" and the edit button', (tester) async {
      final noSummary = makeSession(
        id: 's5',
        number: 5,
        title: 'Unwritten',
        startsAt: DateTime.utc(2026, 10, 1, 18),
        status: SessionStatus.done,
      );
      await pumpSessionsApp(
        tester,
        location: '/campaigns/c1',
        role: CampaignRole.dm,
        sessions: FakeSessionsRepository(
          isDm: true,
          sessions: [oldestSession, noSummary, upcomingSession],
        ),
      );
      await openGeneralSection(tester, 'journal');
      await expandJournal(tester, 's5');
      await expandJournal(tester, 's1');

      expect(find.byKey(const Key('journal-empty-s5')), findsOneWidget);
      expect(find.text('No summary yet'), findsOneWidget);
      expect(find.byKey(const Key('journal-edit-s5')), findsOneWidget);
      expect(find.byKey(const Key('journal-edit-s1')), findsOneWidget);
      expect(find.textContaining('The Mage Tower'), findsNothing);
    });

    testWidgets('the DM saves a summary and it appears in the journal', (tester) async {
      final noSummary = makeSession(
        id: 's5',
        number: 5,
        title: 'Unwritten',
        startsAt: DateTime.utc(2026, 10, 1, 18),
        status: SessionStatus.done,
      );
      final fake = FakeSessionsRepository(isDm: true, sessions: [oldestSession, noSummary]);
      await pumpSessionsApp(
        tester,
        location: '/campaigns/c1',
        role: CampaignRole.dm,
        sessions: fake,
      );
      await openGeneralSection(tester, 'journal');
      await expandJournal(tester, 's5');

      await tapSettle(tester, find.byKey(const Key('journal-edit-s5')));
      expect(find.byKey(const Key('summary-field')), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('summary-field')),
        'They defeated the **dragon**.',
      );
      await tester.tap(find.byKey(const Key('summary-tab-preview')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('summary-preview')), findsOneWidget);
      expect(find.textContaining('dragon'), findsOneWidget);

      await tester.tap(find.byKey(const Key('summary-save')));
      await tester.pumpAndSettle();

      expect(fake.summaryCalls.single.id, 's5');
      expect(fake.summaryCalls.single.markdown, 'They defeated the **dragon**.');
      expect(find.byKey(const Key('journal-summary-s5')), findsOneWidget);
      expect(find.byKey(const Key('journal-empty-s5')), findsNothing);
    });

    testWidgets('an empty summary deletes it', (tester) async {
      final fake = FakeSessionsRepository(isDm: true, sessions: [oldestSession]);
      await pumpSessionsApp(
        tester,
        location: '/campaigns/c1/sessions/s1/summary',
        role: CampaignRole.dm,
        sessions: fake,
      );

      await tester.enterText(find.byKey(const Key('summary-field')), '   ');
      await tester.tap(find.byKey(const Key('summary-save')));
      await tester.pumpAndSettle();

      expect(fake.summaryCalls.single.markdown, isEmpty);
      expect(fake.sessions.single.summaryMarkdown, isNull);
    });

    testWidgets('the summary editor is not available to a player', (tester) async {
      await pumpSessionsApp(
        tester,
        location: '/campaigns/c1/sessions/s1/summary',
        sessions: FakeSessionsRepository(sessions: [oldestSession]),
      );

      expect(find.text('Only the GM can edit the summary.'), findsOneWidget);
      expect(find.byKey(const Key('summary-field')), findsNothing);
    });
  });
}

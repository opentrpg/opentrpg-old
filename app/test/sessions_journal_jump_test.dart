import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/app_pump.dart';
import 'helpers/session_fakes.dart';
import 'sessions_fixtures.dart';

void main() {
  testWidgets('jumping to a session number opens it and clears a search that hides it', (
    tester,
  ) async {
    await pumpSessionsApp(
      tester,
      location: '/campaigns/c1',
      sessions: FakeSessionsRepository(sessions: [pastSession, oldestSession]),
    );
    await openGeneralSection(tester, 'journal');
    await tester.enterText(find.byKey(const Key('journal-search')), 'bridge');
    await tester.pumpAndSettle();
    expect(find.textContaining('The Tavern'), findsNothing);

    await jumpJournal(tester, '1');
    expect(find.text('They met at the tavern.'), findsOneWidget);
    expect(find.textContaining('Crossroads'), findsOneWidget);

    await jumpJournal(tester, '9');
    expect(find.text('Session 9 is not in the journal.'), findsOneWidget);
  });
}

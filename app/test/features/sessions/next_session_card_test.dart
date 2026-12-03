import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/data/campaigns_controller.dart';
import 'package:opentrpg_core/features/campaigns/data/campaigns_repository.dart';
import 'package:opentrpg_core/features/sessions/data/models.dart';
import 'package:opentrpg_core/features/sessions/data/sessions_controllers.dart';
import 'package:opentrpg_core/features/sessions/ui/next_session_card.dart';

import '../../helpers/fakes.dart';
import '../../helpers/session_fakes.dart';

final _now = DateTime.utc(2026, 10, 10, 15);

class _StaleSessionsRepository extends FakeSessionsRepository {
  _StaleSessionsRepository({super.sessions}) : super(now: DateTime.utc(2026, 1, 1));

  int mySessionsCalls = 0;

  @override
  Future<List<Session>> mySessions({DateTime? from, DateTime? to}) {
    mySessionsCalls++;
    return super.mySessions(from: from, to: to);
  }
}

final _ended = makeSession(
  id: 's1',
  number: 1,
  title: 'Ended',
  startsAt: DateTime.utc(2026, 10, 10, 10),
);
final _tomorrow = makeSession(
  id: 's2',
  number: 2,
  title: 'Tomorrow',
  startsAt: DateTime.utc(2026, 10, 11, 18),
);

Future<void> _pump(
  WidgetTester tester, {
  required List<Session> sessions,
  List<String> campaignIds = const ['c1'],
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sessionsOverride(_StaleSessionsRepository(sessions: sessions)),
        sessionsClockProvider.overrideWithValue(() => _now),
        campaignsRepositoryProvider.overrideWithValue(
          FakeCampaignsRepository(campaigns: [for (final id in campaignIds) makeCampaign(id: id)]),
        ),
      ],
      child: const MaterialApp(home: Scaffold(body: NextSessionCard())),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('skips the session that already ended and shows the next one', (tester) async {
    await _pump(tester, sessions: [_ended, _tomorrow]);

    expect(find.byKey(const Key('next-session-card')), findsOneWidget);
    expect(find.textContaining('Tomorrow'), findsOneWidget);
    expect(find.textContaining('Ended'), findsNothing);
  });

  testWidgets('with a single ended session there is no card', (tester) async {
    await _pump(tester, sessions: [_ended]);

    expect(find.byKey(const Key('next-session-card')), findsNothing);
  });

  testWidgets('a session of a campaign that is no longer in the list is not shown', (tester) async {
    await _pump(
      tester,
      sessions: [
        makeSession(id: 's9', campaignId: 'gone', startsAt: DateTime.utc(2026, 10, 11, 18)),
      ],
    );

    expect(find.byKey(const Key('next-session-card')), findsNothing);
  });

  test('deleting or leaving a campaign invalidates the upcoming sessions', () async {
    final sessions = _StaleSessionsRepository(sessions: [_tomorrow]);
    final container = ProviderContainer(
      overrides: [
        sessionsOverride(sessions),
        campaignsRepositoryProvider.overrideWithValue(
          FakeCampaignsRepository(
            campaigns: [
              makeCampaign(),
              makeCampaign(id: 'c2'),
            ],
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(mySessionsControllerProvider, (_, _) {});
    await container.read(mySessionsControllerProvider.future);
    expect(sessions.mySessionsCalls, 1);

    final deleted = campaignDetailControllerProvider('c1');
    container.listen(deleted, (_, _) {});
    await container.read(deleted.future);
    await container.read(deleted.notifier).delete();
    await container.read(mySessionsControllerProvider.future);
    expect(sessions.mySessionsCalls, 2);

    final left = campaignDetailControllerProvider('c2');
    container.listen(left, (_, _) {});
    await container.read(left.future);
    await container.read(left.notifier).leave();
    await container.read(mySessionsControllerProvider.future);
    expect(sessions.mySessionsCalls, 3);
  });
}

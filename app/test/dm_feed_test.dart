import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/activity/activity_repository.dart';
import 'package:opentrpg_core/features/activity/dm_feed.dart';

class _FakeActivity implements ActivityRepository {
  final entries = <ActivityEntry>[];

  @override
  Future<List<ActivityEntry>> list(String campaignId) async => entries;

  @override
  Future<void> log(String campaignId, {String? characterId, required ActivityKind kind, required String title, String? detail}) async {}
}

void main() {
  test('el DM ve el daño, la curación y las tiradas de los jugadores', () async {
    final activity = _FakeActivity();
    final container = ProviderContainer(overrides: [activityRepositoryProvider.overrideWithValue(activity)]);
    addTearDown(container.dispose);
    final feed = container.read(dmFeedProvider.notifier);

    // The first look only remembers the hit points.
    feed.onHitPoints('c', {'k': (name: 'Karl', current: 30, max: 40)});
    expect(container.read(dmFeedProvider), isEmpty);

    feed.onHitPoints('c', {'k': (name: 'Karl', current: 21, max: 40)});
    feed.onHitPoints('c', {'k': (name: 'Karl', current: 21, max: 40)});
    feed.onHitPoints('c', {'k': (name: 'Karl', current: 25, max: 40)});
    var notices = container.read(dmFeedProvider);
    expect(notices.map((n) => n.kind), [DmNoticeKind.damage, DmNoticeKind.healing]);
    expect(notices.first.title, 'Karl');
    expect(notices.first.body, '30 → 21 / 40 PG (−9)');
    expect(notices.last.body, '21 → 25 / 40 PG (+4)');

    activity.entries.add(
      const ActivityEntry(id: 'e1', kind: ActivityKind.roll, title: 'Ataque: Greatsword', detail: '18', characterName: 'Karl'),
    );
    await feed.onActivity('c', 'e1');
    await feed.onActivity('c', 'e1'); // the same entry is shown once
    notices = container.read(dmFeedProvider);
    expect(notices.last.title, 'Karl · Ataque: Greatsword');
    expect(notices.last.body, '18');
    expect(notices, hasLength(3));

    feed.dismiss(notices.first.id);
    expect(container.read(dmFeedProvider), hasLength(2));
  });
}

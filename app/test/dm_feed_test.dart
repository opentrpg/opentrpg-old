import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/activity/activity_repository.dart';
import 'package:opentrpg_core/core/systems/game_system_ui.dart';
import 'package:opentrpg_core/core/systems/system_registry.dart';
import 'package:opentrpg_core/features/activity/activity_scope.dart';
import 'package:opentrpg_core/features/activity/dm_feed.dart';
import 'package:opentrpg_core/features/activity/roll_history.dart';
import 'package:opentrpg_core/features/dice/ui/dice_sheet.dart';
import 'package:opentrpg_core/l10n/core_localizations.dart';
import 'package:opentrpg_dnd5e/dnd5e_ui.dart';

class _FakeActivity implements ActivityRepository {
  final entries = <ActivityEntry>[];
  final logged = <(String?, ActivityKind, String, String?)>[];

  @override
  Future<List<ActivityEntry>> list(String campaignId) async => entries;

  @override
  Future<void> log(
    String campaignId, {
    String? characterId,
    required ActivityKind kind,
    required String title,
    String? detail,
  }) async => logged.add((characterId, kind, title, detail));
}

void main() {
  test('el DM ve el daño, la curación y las tiradas de los jugadores', () async {
    final activity = _FakeActivity();
    final container = ProviderContainer(
      overrides: [activityRepositoryProvider.overrideWithValue(activity)],
    );
    addTearDown(container.dispose);
    final feed = container.read(dmFeedProvider.notifier);
    const system = Dnd5eUi();

    feed.onMeters('c', {
      'k': const PartyMeter(name: 'Karl', current: 30, max: 40, higherIsBetter: true),
    }, system);
    expect(container.read(dmFeedProvider), isEmpty);

    feed.onMeters('c', {
      'k': const PartyMeter(name: 'Karl', current: 21, max: 40, higherIsBetter: true),
    }, system);
    feed.onMeters('c', {
      'k': const PartyMeter(name: 'Karl', current: 21, max: 40, higherIsBetter: true),
    }, system);
    feed.onMeters('c', {
      'k': const PartyMeter(name: 'Karl', current: 25, max: 40, higherIsBetter: true),
    }, system);
    var notices = container.read(dmFeedProvider);
    expect(notices.map((n) => n.kind), [DmNoticeKind.damage, DmNoticeKind.healing]);
    expect(notices.first.title, 'Karl');
    expect(notices.first.body, '30 → 21 / 40 HP (−9)');
    expect(notices.last.body, '21 → 25 / 40 HP (+4)');

    activity.entries.add(
      const ActivityEntry(
        id: 'e1',
        kind: ActivityKind.roll,
        title: 'Ataque: Greatsword',
        detail: '18',
        characterName: 'Karl',
      ),
    );
    await feed.onActivity('c', 'e1', system.rollOutcomes);
    await feed.onActivity('c', 'e1', system.rollOutcomes);
    notices = container.read(dmFeedProvider);
    expect(notices.last.title, 'Karl · Ataque: Greatsword');
    expect(notices.last.body, '18');
    expect(notices, hasLength(3));

    feed.dismiss(notices.first.id);
    expect(container.read(dmFeedProvider), hasLength(2));
  });

  testWidgets('una tirada hecha dentro de la hoja de un personaje se manda al DM', (tester) async {
    final activity = _FakeActivity();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activityRepositoryProvider.overrideWithValue(activity),
          gameSystemsProvider.overrideWithValue(const [Dnd5eUi()]),
        ],
        child: MaterialApp(
          localizationsDelegates: CoreLocalizations.localizationsDelegates,
          home: Scaffold(
            body: Column(
              children: [
                ActivityScope(
                  campaignId: 'c',
                  characterId: 'urk',
                  child: Builder(
                    builder: (context) => TextButton(
                      key: const Key('in-sheet'),
                      onPressed: () => rollAndShow(context, '1d20+5', label: 'Ataque: Hacha'),
                      child: const Text('hoja'),
                    ),
                  ),
                ),
                Builder(
                  builder: (context) => TextButton(
                    key: const Key('loose'),
                    onPressed: () => rollAndShow(context, '1d6'),
                    child: const Text('suelta'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('in-sheet')));
    await tester.pump();
    expect(activity.logged, hasLength(1));
    final (character, kind, title, detail) = activity.logged.single;
    expect((character, kind, title), ('urk', ActivityKind.roll, 'Ataque: Hacha'));
    expect(detail, contains('1d20+5'));

    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('loose')));
    await tester.pump();
    expect(activity.logged, hasLength(1));
  });

  testWidgets('el historial muestra solo las tiradas, con el total aparte', (tester) async {
    final activity = _FakeActivity()
      ..entries.addAll([
        ActivityEntry(
          id: 'r2',
          kind: ActivityKind.roll,
          title: 'Ataque: Hacha',
          detail: '20 · critical · 1d20+5 → [15] + 5',
          characterName: 'Urk',
          at: DateTime(2026, 12, 2, 21, 5),
        ),
        const ActivityEntry(
          id: 'a1',
          kind: ActivityKind.ability,
          title: 'Furia',
          characterName: 'Urk',
        ),
        const ActivityEntry(
          id: 'r1',
          kind: ActivityKind.roll,
          title: 'Iniciativa',
          detail: '7 · 1d20 → [7]',
          characterName: 'Karl',
        ),
      ]);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activityRepositoryProvider.overrideWithValue(activity),
          gameSystemsProvider.overrideWithValue(const [Dnd5eUi()]),
        ],
        child: const MaterialApp(
          localizationsDelegates: CoreLocalizations.localizationsDelegates,
          home: Scaffold(body: RollHistoryList(campaignId: 'c')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Urk · Ataque: Hacha'), findsOneWidget);
    expect(find.text('Karl · Iniciativa'), findsOneWidget);
    expect(find.text('Urk · Furia'), findsNothing);
    expect(find.text('20'), findsOneWidget);
    expect(find.textContaining('Critical!'), findsOneWidget);
    expect(find.textContaining('critical'), findsNothing);
  });

  test('a rising meter where lower is better is shown as harm', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final feed = container.read(dmFeedProvider.notifier);
    const system = Dnd5eUi();
    PartyMeter stress(int current) =>
        PartyMeter(name: 'Vex', current: current, max: 6, higherIsBetter: false);
    feed.onMeters('c', {'v': stress(1)}, system);
    feed.onMeters('c', {'v': stress(2)}, system);
    feed.onMeters('c', {'v': stress(0)}, system);
    final kinds = container.read(dmFeedProvider).map((n) => n.kind);
    expect(kinds, [DmNoticeKind.damage, DmNoticeKind.healing]);
  });
}

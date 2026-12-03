import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/realtime/event_sequence.dart';
import 'package:opentrpg_core/core/realtime/realtime_events.dart';
import 'package:opentrpg_core/core/realtime/signalr_realtime_hub.dart';
import 'package:opentrpg_dnd5e/dnd5e_ui.dart';
import 'package:opentrpg_dnd5e/encounter/encounter_controller.dart';
import 'package:opentrpg_dnd5e/encounter/encounter_models.dart';
import 'package:opentrpg_dnd5e/encounter/encounter_repository.dart';

import 'helpers/encounter_fakes.dart';
import 'helpers/network_change_helpers.dart';

class _CountingEncounter extends FakeEncounterRepository {
  int reads = 0;

  @override
  Future<Encounter> get(String campaignId) {
    reads++;
    return super.get(campaignId);
  }
}

final _refProvider = Provider<Ref>((ref) => ref);

Map<String, Object?> _event(int seq, int? prev, {String type = 'party.stash.updated'}) => {
  'type': type,
  'campaignId': 'c1',
  'seq': seq,
  'prev': prev,
};

void main() {
  group('EventSequence', () {
    test('applies the chain once and drops what it already has', () {
      final sequence = EventSequence()..follow('c1');

      expect(sequence.receive(_event(11, 10)).single, isA<PartyStashUpdated>());
      expect(sequence.receive(_event(12, 11)).single, isA<PartyStashUpdated>());
      expect(sequence.receive(_event(12, 11)), isEmpty);
      expect(sequence.receive(_event(11, 10)), isEmpty);
      expect(sequence.last, 12);
    });

    test('a hole in the chain keeps the event and asks for a full refresh', () {
      final sequence = EventSequence()
        ..follow('c1')
        ..joined(20);

      final events = sequence.receive(_event(25, 23));

      expect(events.map((e) => e.runtimeType), [PartyStashUpdated, SyncGap]);
      expect(sequence.last, 25);
    });

    test('sync.gap asks for a full refresh and moves to the current seq', () {
      final sequence = EventSequence()
        ..follow('c1')
        ..joined(5);

      expect(sequence.receive(_event(90, null, type: 'sync.gap')).single, isA<SyncGap>());
      expect(sequence.last, 90);
    });

    test('events outside the chain pass through without moving it', () {
      final sequence = EventSequence()
        ..follow('c1')
        ..joined(30)
        ..joined(28);

      expect(sequence.receive(_event(40, null)).single, isA<PartyStashUpdated>());
      expect(sequence.receive({..._event(41, 7), 'campaignId': 'c2'}).single, isA<PartyStashUpdated>());
      expect(sequence.last, 30);

      sequence.follow('c2');
      expect(sequence.last, isNull);
    });

    test('a resumed join keeps the replayed chain even when the join result arrives first', () {
      final sequence = EventSequence()
        ..follow('c1')
        ..joined(10)
        ..joined(13);

      expect(sequence.receive(_event(11, 10)), hasLength(1));
      expect(sequence.receive(_event(12, 11)), hasLength(1));
      expect(sequence.receive(_event(13, 12)), hasLength(1));
      expect(sequence.last, 13);
    });

    test('an event seen outside the chain is not applied again when it is replayed', () {
      final sequence = EventSequence()
        ..follow('c1')
        ..joined(50);

      expect(sequence.receive(_event(52, null)), hasLength(1));
      expect(sequence.receive(_event(52, null)), isEmpty);
      expect(sequence.receive(_event(51, 50)), hasLength(1));
      expect(sequence.receive(_event(52, 51)), isEmpty);
      expect(sequence.receive(_event(53, 52)), hasLength(1));
      expect(sequence.last, 53);
    });
  });

  test('after a reconnection it joins again with the last seq it applied', () async {
    final links = FakeHubLinks();
    final hub = SignalRRealtimeHub(
      endpoint: () => (baseUrl: 'https://trpg.example.com', pinnedFingerprint: null),
      accessToken: () async => 'token',
      linkFactory: links.call,
    );
    addTearDown(hub.dispose);
    final received = <CampaignEvent>[];
    hub.events.listen(received.add);
    await hub.connect('c1');
    final link = links.created.single;

    link.emit(_event(101, 100));
    link.emit(_event(101, 100));
    link.drop();
    link.reconnected();
    await pumpEventQueue();

    expect(received.map((e) => e.runtimeType), [PartyStashUpdated]);
    expect(link.invocations, ['JoinCampaign c1,null', 'JoinCampaign c1,101']);
  });

  test('the full refresh of D&D 5e also reloads the encounter', () async {
    final encounter = _CountingEncounter();
    final container = ProviderContainer(
      overrides: [encounterRepositoryProvider.overrideWithValue(encounter)],
    );
    addTearDown(container.dispose);
    container.listen(encounterControllerProvider('c1'), (_, _) {});
    await container.read(encounterControllerProvider('c1').future);

    const Dnd5eUi().onRealtimeRefresh(container.read(_refProvider), 'c1');
    await container.read(encounterControllerProvider('c1').future);

    expect(encounter.reads, 2);
  });
}

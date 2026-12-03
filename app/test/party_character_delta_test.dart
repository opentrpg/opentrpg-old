import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/realtime/character_delta.dart';
import 'package:opentrpg_core/features/characters/data/character_refresh.dart';
import 'package:opentrpg_dnd5e/session/data/party_repository.dart';
import 'package:opentrpg_dnd5e/session/party_controller.dart';
import 'package:opentrpg_dnd5e/session/party_models.dart';

import 'helpers/party_fakes.dart';

class _CountingParty extends FakePartyRepository {
  _CountingParty({super.members});

  int reads = 0;

  @override
  Future<List<PartyMember>> party(String campaignId) {
    reads++;
    return super.party(campaignId);
  }
}

PartyMember _member({int version = 4, int hitPointsCurrent = 20}) => PartyMember.fromJson({
  'id': 'ch1',
  'name': 'Thorin',
  'hitPointsCurrent': hitPointsCurrent,
  'hitPointsMax': 28,
  'temporaryHitPoints': 0,
  'inspirationMax': 1,
  'version': version,
});

CharacterDelta _delta(int base, {bool full = true}) => CharacterDelta.tryParse({
  'version': base + 1,
  'base': base,
  if (full) ...{
    'updatedAt': '2026-12-04T10:00:00Z',
    'hitPointsCurrent': 9,
    'temporaryHitPoints': 2,
  },
})!;

Future<(ProviderContainer, _CountingParty)> _party() async {
  final repository = _CountingParty(members: [_member()]);
  final container = ProviderContainer(
    overrides: [partyRepositoryProvider.overrideWithValue(repository)],
  );
  addTearDown(container.dispose);
  container.listen(partyControllerProvider('c1'), (_, _) {});
  await container.read(partyControllerProvider('c1').future);
  return (container, repository);
}

void _publish(ProviderContainer container, CharacterDelta delta) => container
    .read(characterDeltaFeedProvider('c1').notifier)
    .publish((characterId: 'ch1', delta: delta));

void main() {
  group('party on character deltas', () {
    test('a delta that follows the member version patches it without a request', () async {
      final (container, repository) = await _party();

      _publish(container, _delta(4));
      final member = container.read(partyControllerProvider('c1')).requireValue.single;

      expect(repository.reads, 1);
      expect((member.hitPointsCurrent, member.temporaryHitPoints, member.version), (9, 2, 5));
    });

    test('a version gap or a shared delta refetches the party', () async {
      final (container, repository) = await _party();

      _publish(container, _delta(6));
      await container.read(partyControllerProvider('c1').future);
      _publish(container, _delta(4, full: false));
      await container.read(partyControllerProvider('c1').future);

      expect(repository.reads, 3);
    });

    test('a delta the member already holds changes nothing', () async {
      final (container, repository) = await _party();

      _publish(container, _delta(3));

      expect(repository.reads, 1);
      expect(
        container.read(partyControllerProvider('c1')).requireValue.single.hitPointsCurrent,
        20,
      );
    });
  });
}

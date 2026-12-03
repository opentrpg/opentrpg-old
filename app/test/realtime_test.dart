import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/realtime/realtime_events.dart';
import 'package:opentrpg_dnd5e/dnd5e_events.dart';

void main() {
  group('CampaignEvent.fromJson', () {
    test('recognises every type and its fields', () {
      final event = CampaignEvent.fromJson({
        'type': 'character.updated',
        'campaignId': 'c1',
        'characterId': 'ch1',
        'entityId': null,
        'at': '2026-10-06T18:30:00+00:00',
      });
      expect(event, isA<CharacterUpdated>());
      expect(event.campaignId, 'c1');
      expect(event.characterId, 'ch1');
      expect(event.entityId, isNull);
      expect(event.at, DateTime.utc(2026, 10, 6, 18, 30));

      const types = {
        'message.received': MessageReceived,
        'message.read': MessageRead,
        'party.rest': PartyRest,
        'party.newDay': PartyNewDay,
        'party.stash.updated': PartyStashUpdated,
        'shop.updated': ShopUpdated,
        'changeRequest.updated': ChangeRequestUpdated,
        'session.updated': SessionUpdated,
        'restRequest.updated': RestRequestUpdated,
        'levelUp.granted': LevelUpGranted,
        'levelUp.completed': LevelUpCompleted,
        'levelUp.seen': LevelUpSeen,
        'membership.removed': MembershipRemoved,
      };
      for (final MapEntry(key: type, value: expected) in types.entries) {
        final parsed = dnd5eEventOf(CampaignEvent.fromJson({'type': type, 'campaignId': 'c1'}));
        expect(parsed.runtimeType, expected, reason: type);
      }
    });

    test('accepts PascalCase keys and keeps unknown types as Unknown', () {
      final event = CampaignEvent.fromJson({
        'Type': 'shop.updated',
        'CampaignId': 'C1',
        'EntityId': 's1',
      });
      expect(event, isA<ShopUpdated>());
      expect(event.entityId, 's1');
      expect(event.isFor('c1'), isTrue);

      final unknown = CampaignEvent.fromJson({'type': 'dragon.arrived', 'campaignId': 'c1'});
      expect(unknown, isA<UnknownCampaignEvent>());
      expect((unknown as UnknownCampaignEvent).rawType, 'dragon.arrived');
      expect(unknown.at, isNull);
    });
  });
}

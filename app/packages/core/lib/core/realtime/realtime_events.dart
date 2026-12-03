import 'package:flutter/foundation.dart';

import 'character_delta.dart';

export 'character_delta.dart' show CharacterDelta;

part 'realtime_event_types.dart';

typedef _EventFactory = CampaignEvent Function({
  required String campaignId,
  String? characterId,
  String? entityId,
  DateTime? at,
});

@immutable
sealed class CampaignEvent {
  const CampaignEvent({required this.campaignId, this.characterId, this.entityId, this.at});

  factory CampaignEvent.fromJson(Map<Object?, Object?> json) {
    final fields = {for (final e in json.entries) '${e.key}'.toLowerCase(): e.value};
    String? text(String key) => switch (fields[key.toLowerCase()]) {
      final String value when value.isNotEmpty => value,
      _ => null,
    };
    final type = text('type') ?? '';
    final campaignId = text('campaignId') ?? '';
    final characterId = text('characterId');
    final entityId = text('entityId');
    final rawAt = text('at');
    final at = rawAt == null ? null : DateTime.tryParse(rawAt);
    if (type == CharacterUpdated.type) {
      return CharacterUpdated(
        campaignId: campaignId,
        characterId: characterId,
        entityId: entityId,
        at: at,
        delta: CharacterDelta.tryParse(fields['delta']),
      );
    }
    final make = _byType[type];
    if (make == null) {
      return UnknownCampaignEvent(
        rawType: type,
        campaignId: campaignId,
        characterId: characterId,
        entityId: entityId,
        at: at,
        data: Map.unmodifiable(json),
      );
    }
    return make(campaignId: campaignId, characterId: characterId, entityId: entityId, at: at);
  }

  static const Map<String, _EventFactory> _byType = {
    MessageReceived.type: MessageReceived.new,
    MessageRead.type: MessageRead.new,
    PartyStashUpdated.type: PartyStashUpdated.new,
    ShopUpdated.type: ShopUpdated.new,
    ChangeRequestUpdated.type: ChangeRequestUpdated.new,
    ChangeRequestResolved.type: ChangeRequestResolved.new,
    InvitationReceived.type: InvitationReceived.new,
    MembersUpdated.type: MembersUpdated.new,
    SessionUpdated.type: SessionUpdated.new,
    RestRequestUpdated.type: RestRequestUpdated.new,
    MembershipRemoved.type: MembershipRemoved.new,
    CampaignUpdated.type: CampaignUpdated.new,
    MapUpdated.type: MapUpdated.new,
    MapFogUpdated.type: MapFogUpdated.new,
    ActivityLogged.type: ActivityLogged.new,
    SyncGap.type: SyncGap.new,
  };

  final String campaignId;

  final String? characterId;

  final String? entityId;

  final DateTime? at;

  bool isFor(String id) => campaignId.toLowerCase() == id.toLowerCase();
}

final class MessageReceived extends CampaignEvent {
  const MessageReceived({required super.campaignId, super.characterId, super.entityId, super.at});

  static const type = 'message.received';
}

final class CharacterUpdated extends CampaignEvent {
  const CharacterUpdated({
    required super.campaignId,
    super.characterId,
    super.entityId,
    super.at,
    this.delta,
  });

  final CharacterDelta? delta;

  static const type = 'character.updated';
}

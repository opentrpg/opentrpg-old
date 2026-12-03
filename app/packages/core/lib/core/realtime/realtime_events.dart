import 'package:flutter/foundation.dart';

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
    CharacterUpdated.type: CharacterUpdated.new,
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
  const CharacterUpdated({required super.campaignId, super.characterId, super.entityId, super.at});

  static const type = 'character.updated';
}

final class PartyStashUpdated extends CampaignEvent {
  const PartyStashUpdated({required super.campaignId, super.characterId, super.entityId, super.at});

  static const type = 'party.stash.updated';
}

final class ShopUpdated extends CampaignEvent {
  const ShopUpdated({required super.campaignId, super.characterId, super.entityId, super.at});

  static const type = 'shop.updated';
}

final class ChangeRequestUpdated extends CampaignEvent {
  const ChangeRequestUpdated({
    required super.campaignId,
    super.characterId,
    super.entityId,
    super.at,
  });

  static const type = 'changeRequest.updated';
}

final class ChangeRequestResolved extends CampaignEvent {
  const ChangeRequestResolved({
    required super.campaignId,
    super.characterId,
    super.entityId,
    super.at,
  });

  static const type = 'changeRequest.resolved';
}

final class InvitationReceived extends CampaignEvent {
  const InvitationReceived({
    required super.campaignId,
    super.characterId,
    super.entityId,
    super.at,
  });

  static const type = 'invitation.received';
}

final class MembersUpdated extends CampaignEvent {
  const MembersUpdated({required super.campaignId, super.characterId, super.entityId, super.at});

  static const type = 'members.updated';
}

final class SessionUpdated extends CampaignEvent {
  const SessionUpdated({required super.campaignId, super.characterId, super.entityId, super.at});

  static const type = 'session.updated';
}

final class RestRequestUpdated extends CampaignEvent {
  const RestRequestUpdated({
    required super.campaignId,
    super.characterId,
    super.entityId,
    super.at,
  });

  static const type = 'restRequest.updated';
}

final class MembershipRemoved extends CampaignEvent {
  const MembershipRemoved({required super.campaignId, super.characterId, super.entityId, super.at});

  static const type = 'membership.removed';
}

final class CampaignUpdated extends CampaignEvent {
  const CampaignUpdated({required super.campaignId, super.characterId, super.entityId, super.at});

  static const type = 'campaign.updated';
}

final class MapUpdated extends CampaignEvent {
  const MapUpdated({required super.campaignId, super.characterId, super.entityId, super.at});

  static const type = 'map.updated';
}

final class MapFogUpdated extends CampaignEvent {
  const MapFogUpdated({required super.campaignId, super.characterId, super.entityId, super.at});

  static const type = 'map.fog.updated';
}

final class ActivityLogged extends CampaignEvent {
  const ActivityLogged({required super.campaignId, super.characterId, super.entityId, super.at});

  static const type = 'activity.logged';
}

final class SyncGap extends CampaignEvent {
  const SyncGap({required super.campaignId, super.characterId, super.entityId, super.at});

  static const type = 'sync.gap';
}

class UnknownCampaignEvent extends CampaignEvent {
  const UnknownCampaignEvent({
    required this.rawType,
    required super.campaignId,
    super.characterId,
    super.entityId,
    super.at,
    this.data = const {},
  });

  final String rawType;

  final Map<Object?, Object?> data;
}

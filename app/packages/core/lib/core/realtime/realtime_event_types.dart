part of 'realtime_events.dart';

final class MessageRead extends CampaignEvent {
  const MessageRead({required super.campaignId, super.characterId, super.entityId, super.at});

  static const type = 'message.read';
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

import 'package:opentrpg_core/core/realtime/realtime_events.dart';

final class PartyRest extends UnknownCampaignEvent {
  const PartyRest({required super.campaignId, super.characterId, super.entityId, super.at})
    : super(rawType: type);

  static const type = 'party.rest';
}

final class PartyNewDay extends UnknownCampaignEvent {
  const PartyNewDay({required super.campaignId, super.characterId, super.entityId, super.at})
    : super(rawType: type);

  static const type = 'party.newDay';
}

final class LevelUpGranted extends UnknownCampaignEvent {
  const LevelUpGranted({required super.campaignId, super.characterId, super.entityId, super.at})
    : super(rawType: type);

  static const type = 'levelUp.granted';
}

final class LevelUpCompleted extends UnknownCampaignEvent {
  const LevelUpCompleted({required super.campaignId, super.characterId, super.entityId, super.at})
    : super(rawType: type);

  static const type = 'levelUp.completed';
}

final class LevelUpSeen extends UnknownCampaignEvent {
  const LevelUpSeen({required super.campaignId, super.characterId, super.entityId, super.at})
    : super(rawType: type);

  static const type = 'levelUp.seen';
}

final class EncounterUpdated extends UnknownCampaignEvent {
  const EncounterUpdated({required super.campaignId, super.characterId, super.entityId, super.at})
    : super(rawType: type);

  static const type = 'encounter.updated';
}

CampaignEvent dnd5eEventOf(CampaignEvent event) => switch (event) {
  PartyRest() ||
  PartyNewDay() ||
  LevelUpGranted() ||
  LevelUpCompleted() ||
  LevelUpSeen() ||
  EncounterUpdated() => event,
  UnknownCampaignEvent(rawType: PartyRest.type) => PartyRest(
    campaignId: event.campaignId,
    characterId: event.characterId,
    entityId: event.entityId,
    at: event.at,
  ),
  UnknownCampaignEvent(rawType: PartyNewDay.type) => PartyNewDay(
    campaignId: event.campaignId,
    characterId: event.characterId,
    entityId: event.entityId,
    at: event.at,
  ),
  UnknownCampaignEvent(rawType: LevelUpGranted.type) => LevelUpGranted(
    campaignId: event.campaignId,
    characterId: event.characterId,
    entityId: event.entityId,
    at: event.at,
  ),
  UnknownCampaignEvent(rawType: LevelUpCompleted.type) => LevelUpCompleted(
    campaignId: event.campaignId,
    characterId: event.characterId,
    entityId: event.entityId,
    at: event.at,
  ),
  UnknownCampaignEvent(rawType: LevelUpSeen.type) => LevelUpSeen(
    campaignId: event.campaignId,
    characterId: event.characterId,
    entityId: event.entityId,
    at: event.at,
  ),
  UnknownCampaignEvent(rawType: EncounterUpdated.type) => EncounterUpdated(
    campaignId: event.campaignId,
    characterId: event.characterId,
    entityId: event.entityId,
    at: event.at,
  ),
  _ => event,
};

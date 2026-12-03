import 'package:opentrpg_core/core/realtime/realtime_events.dart';

final class PartyRest extends UnknownCampaignEvent {
  const PartyRest({required super.campaignId, super.characterId, super.entityId, super.at})
    : super(rawType: type);

  static const type = 'party.rest';
}

final class LevelUpGranted extends UnknownCampaignEvent {
  const LevelUpGranted({required super.campaignId, super.characterId, super.entityId, super.at})
    : super(rawType: type);

  static const type = 'levelUp.granted';
}

final class EncounterUpdated extends UnknownCampaignEvent {
  const EncounterUpdated({required super.campaignId, super.characterId, super.entityId, super.at})
    : super(rawType: type);

  static const type = 'encounter.updated';
}

CampaignEvent dnd5eEventOf(CampaignEvent event) => switch (event) {
  PartyRest() || LevelUpGranted() || EncounterUpdated() => event,
  UnknownCampaignEvent(rawType: PartyRest.type) => PartyRest(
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
  UnknownCampaignEvent(rawType: EncounterUpdated.type) => EncounterUpdated(
    campaignId: event.campaignId,
    characterId: event.characterId,
    entityId: event.entityId,
    at: event.at,
  ),
  _ => event,
};

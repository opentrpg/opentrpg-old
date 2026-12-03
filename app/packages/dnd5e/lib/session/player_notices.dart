import 'package:opentrpg_core/core/alerts/alert_kind.dart';
import 'package:opentrpg_core/core/realtime/realtime_events.dart';
import 'package:opentrpg_core/core/systems/game_system_ui.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/l10n/device_locale.dart';

import '../characters/models.dart';
import '../dnd5e_events.dart';
import '../encounter/encounter_repository.dart';
import '../l10n/dnd5e_l10n.dart';

Future<CampaignEventNotice?> dnd5ePlayerNotice(
  UnknownCampaignEvent event, {
  required Future<CharacterDetail?> Function(String characterId) ownCharacter,
  required ProviderReader read,
}) async {
  final l = lookupDnd5eLocalizations(deviceLocale());
  switch (dnd5eEventOf(event)) {
    case LevelUpGranted(:final characterId?):
      final level = (await ownCharacter(characterId))?.pendingLevelUpTo;
      if (level == null) return null;
      return CampaignEventNotice(
        id: 'level-up',
        text: l.levelUpCardTitle('$level'),
        openSession: true,
        alert: AlertKind.levelGranted,
        key: 'level-up:$characterId:$level',
      );
    case PartyRest():
      return CampaignEventNotice(
        id: 'rest',
        text: l.dnd5eNoticeRest,
        icon: AppIcons.campfire,
        alert: AlertKind.rest,
      );
    case PartyNewDay():
      return CampaignEventNotice(
        id: 'new-day',
        text: l.dnd5eNoticeNewDay,
        icon: AppIcons.sun,
        alert: AlertKind.newDay,
      );
    case EncounterUpdated(:final campaignId):
      return _turn(campaignId, ownCharacter, read, l);
    default:
      return null;
  }
}

Future<CampaignEventNotice?> _turn(
  String campaignId,
  Future<CharacterDetail?> Function(String characterId) ownCharacter,
  ProviderReader read,
  Dnd5eLocalizations l,
) async {
  try {
    final encounter = await read(encounterRepositoryProvider).get(campaignId);
    final active = encounter.active;
    final characterId = active?.characterId;
    if (active == null || characterId == null) return null;
    if (await ownCharacter(characterId) == null) return null;
    return CampaignEventNotice(
      id: 'turn',
      text: l.dnd5eNoticeTurn(active.name),
      alert: AlertKind.yourTurn,
      key: 'turn:$campaignId:${encounter.round}:${active.id}',
      inApp: false,
    );
  } catch (_) {
    return null;
  }
}

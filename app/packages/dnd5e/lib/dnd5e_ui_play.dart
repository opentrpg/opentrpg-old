import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/alerts/alert_cue.dart';
import 'package:opentrpg_core/core/alerts/alert_kind.dart';
import 'package:opentrpg_core/core/realtime/character_delta.dart';
import 'package:opentrpg_core/core/realtime/realtime_events.dart';
import 'package:opentrpg_core/core/systems/game_system_ui.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/features/characters/data/character_refresh.dart';
import 'package:opentrpg_core/l10n/device_locale.dart';

import 'catalog/domain/catalog_format.dart' show formatCostCp, formatShortfallCp;
import 'characters/domain/character_format.dart' show copperToGoldText;
import 'characters/domain/class_theme.dart';
import 'characters/models.dart';
import 'dnd5e_events.dart';
import 'encounter/encounter_controller.dart' show encounterControllerProvider;
import 'encounter/own_encounter.dart' show ownEncounterProvider;
import 'items/money_format.dart' as money;
import 'i18n/glossary.dart';
import 'l10n/dnd5e_l10n.dart';
import 'session/dnd5e_delta_patch.dart';

mixin Dnd5ePlayUi on GameSystemUi {
  @override
  String formatMoney(int minorUnits) => money.formatMoney(minorUnits);

  @override
  List<String> moneyBreakdown(int minorUnits) => money.moneyBreakdown(minorUnits);

  @override
  String formatPrice(int minorUnits) => formatCostCp(minorUnits);

  @override
  String formatShortfall(int missing, int price) => formatShortfallCp(missing, price);

  @override
  String get moneyInputUnit => goldCoinLabel;

  @override
  String moneyInputText(int minorUnits) => copperToGoldText(minorUnits);

  @override
  int? parseMoney(String text, {bool allowNegative = false}) =>
      money.parseGoldToCp(text, allowNegative: allowNegative);

  @override
  AppIcons? breakdownIcon(BreakdownPart part) {
    switch (part.source) {
      case 'proficiency' || 'expertise':
        return AppIcons.dice;
      case 'armor' || 'shield':
        return AppIcons.shield;
      case 'race' || 'subrace':
        return AppIcons.users;
    }
    if (part.source != 'class' && part.source != 'feature') return null;
    final label = part.label.toLowerCase();
    for (final theme in classThemes.values) {
      if (label.contains(theme.label.toLowerCase())) return theme.icon;
    }
    return null;
  }

  @override
  void onRealtimeEvent(Ref ref, UnknownCampaignEvent event) {
    switch (dnd5eEventOf(event)) {
      case PartyRest(:final campaignId) || PartyNewDay(:final campaignId):
        refreshCampaignCharacters(ref, campaignId, null);
      case LevelUpGranted(:final campaignId, :final characterId):
        refreshCampaignCharacters(ref, campaignId, characterId);
      case EncounterUpdated(:final campaignId):
        ref.invalidate(encounterControllerProvider(campaignId));
        ref.invalidate(ownEncounterProvider(campaignId));
      default:
        break;
    }
  }

  @override
  CharacterDeltaPatch get deltaPatch => const Dnd5eDeltaPatch();

  @override
  void onRealtimeRefresh(Ref ref, String campaignId) {
    ref.invalidate(encounterControllerProvider(campaignId));
    ref.invalidate(ownEncounterProvider(campaignId));
  }

  @override
  Future<CampaignEventNotice?> playerNotice(
    UnknownCampaignEvent event, {
    required Future<CharacterDetail?> Function(String characterId) ownCharacter,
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
          cue: AlertCue.levelUp,
        );
      case PartyRest():
        return CampaignEventNotice(
          id: 'rest',
          text: l.dnd5eNoticeRest,
          icon: AppIcons.campfire,
          alert: AlertKind.rest,
          cue: AlertCue.rest,
        );
      default:
        return null;
    }
  }
}

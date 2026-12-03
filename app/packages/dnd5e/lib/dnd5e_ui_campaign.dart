import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable, ProviderOrFamily;
import 'package:opentrpg_core/core/characters/change_detail.dart';
import 'package:opentrpg_core/core/systems/game_system_ui.dart';
import 'package:opentrpg_core/l10n/device_locale.dart';

import 'characters/domain/change_details.dart' show describeDnd5eChange;
import 'characters/domain/class_theme.dart';
import 'characters/models.dart';
import 'encounter/ui/encounter_page.dart' show EncounterFrame;
import 'l10n/dnd5e_l10n.dart';
import 'session/campaign_rules_section.dart';
import 'session/data/party_repository.dart';
import 'session/party_controller.dart';
import 'session/party_models.dart';
import 'session/party_panel.dart';

mixin Dnd5eCampaignUi on GameSystemUi {
  @override
  Widget? campaignRulesSection(String campaignId) => CampaignRulesSection(campaignId: campaignId);

  @override
  Widget mapTable(BuildContext context, String campaignId, {required Widget table}) =>
      EncounterFrame(
        campaignId: campaignId,
        center: table,
        idleTitle: lookupDnd5eLocalizations(deviceLocale()).dnd5eTableIdleTitle,
      );

  @override
  Widget partyPanel(BuildContext context, String campaignId, {PartyColumnsBuilder? columns}) =>
      Dnd5ePartyPanel(campaignId: campaignId, columns: columns);

  @override
  ProviderListenable<List<TableCharacter>> tableCharacters(String campaignId) =>
      partyControllerProvider(campaignId).select(
        (party) => [for (final m in party.value ?? const <PartyMember>[]) (id: m.id, name: m.name)],
      );

  @override
  ProviderListenable<Map<String, PartyHitPoints>> partyHitPoints(String campaignId) =>
      partyControllerProvider(campaignId).select(
        (party) => {
          for (final m in party.value ?? const <PartyMember>[])
            m.id: (name: m.name, current: m.hitPointsCurrent, max: m.hitPointsMax),
        },
      );

  @override
  List<ProviderOrFamily> tableProviders(String campaignId) => [partyControllerProvider(campaignId)];

  @override
  String rosterSubtitle(CharacterSummary summary) {
    final l = lookupDnd5eLocalizations(deviceLocale());
    final line = Dnd5eRosterLine.of(summary);
    return [
      ?line.raceLabel,
      line.classes.isEmpty ? l.partyMemberNoClass : classesLabel(line.classes),
      if (line.classes.isNotEmpty) l.catalogLevelNumber(line.level),
    ].join(' · ');
  }

  @override
  String? rosterStatus(CharacterSummary summary) {
    final line = Dnd5eRosterLine.of(summary);
    final max = line.hitPointsMax;
    if (max == null) return null;
    return lookupDnd5eLocalizations(deviceLocale())
        .partyMemberHp(line.hitPointsCurrent ?? max, max);
  }

  @override
  ChangeDetail? describeChangeRequest(ChangeRequest request) => describeDnd5eChange(request);

  @override
  String? staleScope(String campaignId) => PartyRepository.partyPath(campaignId);

  @override
  SystemAccent? get sampleAccent {
    final wizard = classThemeOf('wizard');
    return SystemAccent(icon: wizard.icon, light: wizard.accentLight, dark: wizard.accentDark);
  }
}

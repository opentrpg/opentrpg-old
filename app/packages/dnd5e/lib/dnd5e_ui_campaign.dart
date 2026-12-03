import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable, ProviderOrFamily;
import 'package:opentrpg_core/core/alerts/alert_cue.dart';
import 'package:opentrpg_core/core/characters/change_detail.dart';
import 'package:opentrpg_core/core/systems/game_system_ui.dart';
import 'package:opentrpg_core/l10n/device_locale.dart';

import 'characters/domain/change_details.dart' show describeDnd5eChange;
import 'characters/models.dart';
import 'encounter/ui/encounter_page.dart' show EncounterFrame;
import 'l10n/dnd5e_l10n.dart';
import 'session/campaign_rules_section.dart';
import 'session/level_grants.dart';
import 'session/data/party_repository.dart';
import 'session/party_controller.dart';
import 'session/party_models.dart';
import 'session/party_panel.dart';
import 'sounds/change_cue.dart';
import 'sounds/pack_sounds.dart';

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
        (party) => [
          for (final m in party.value ?? const <PartyMember>[])
            (
              id: m.id,
              name: m.name,
              detail: memberClassesLabel(m, lookupDnd5eLocalizations(deviceLocale())),
            ),
        ],
      );

  @override
  List<ProviderOrFamily> tableProviders(String campaignId) => [
    partyControllerProvider(campaignId),
    levelGrantsProvider(campaignId),
  ];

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
  String characterClassLevel(CharacterSummary summary) {
    final classes = Dnd5eRosterLine.of(summary).classes;
    return classes.isEmpty
        ? lookupDnd5eLocalizations(deviceLocale()).partyMemberNoClass
        : classesLabel(classes);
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
  ProviderListenable<Object?>? campaignSounds(String campaignId) =>
      campaignPackSoundsProvider(campaignId);

  @override
  Future<String?> resolveSound(
    Ref ref, {
    required String campaignId,
    AlertCue? cue,
    String? elementSound,
  }) => ref.read(packSoundsProvider).resolve(campaignId, cue: cue, elementSound: elementSound);

  @override
  AlertCue? changeCue(CharacterDetail before, CharacterDetail after) =>
      dnd5eChangeCue(before, after);
}

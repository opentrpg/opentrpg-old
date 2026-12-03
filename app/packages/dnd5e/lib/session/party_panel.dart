import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/systems/game_system_ui.dart' show PartyColumnsBuilder;
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/features/session/ui/session_feedback.dart';

import '../catalog/data/catalog_controllers.dart';
import '../l10n/dnd5e_l10n.dart';
import 'party_action_bar.dart';
import 'party_controller.dart';
import 'party_models.dart';
import 'party_panel_actions.dart';
import 'ui/dm/dm_character_sheet.dart';
import 'ui/dm/party_roster.dart';

class Dnd5ePartyPanel extends ConsumerStatefulWidget {
  const Dnd5ePartyPanel({super.key, required this.campaignId, this.columns});

  final String campaignId;
  final PartyColumnsBuilder? columns;

  @override
  ConsumerState<Dnd5ePartyPanel> createState() => _Dnd5ePartyPanelState();
}

const _encounterMinWidth = 840.0;

class _Dnd5ePartyPanelState extends ConsumerState<Dnd5ePartyPanel>
    with PartyPanelActions<Dnd5ePartyPanel> {
  bool _showNpcs = false;

  @override
  String get campaignId => widget.campaignId;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final partyAsync = ref.watch(partyControllerProvider(campaignId));
    final party = partyAsync.value ?? const <PartyMember>[];
    final conditions = ref.watch(conditionsProvider(null)).value ?? const [];
    Widget rosterOf(List<PartyMember> members, {Key key = const Key('party-roster')}) =>
        PartyRoster(
          members: members,
          cardKey: key,
          selected: selected,
          conditions: conditions,
          onToggle: toggle,
          onOpen: (m) => showDmCharacterSheet(context, campaignId: campaignId, characterId: m.id),
        );
    final npcCount = party.where((m) => m.ownerUserId == null).length;
    final roster = Column(
      key: const Key('party-roster-section'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          l.partyTitle,
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
          trailing: npcCount == 0
              ? null
              : TextButton.icon(
                  key: const Key('party-npcs-toggle'),
                  onPressed: () => setState(() => _showNpcs = !_showNpcs),
                  iconAlignment: IconAlignment.end,
                  icon: Icon(_showNpcs ? Icons.expand_less : Icons.chevron_right),
                  label: Text(l.partyNpcsLink(npcCount)),
                ),
        ),
        partyAsync.when(
          skipLoadingOnReload: true,
          loading: () => const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, _) => Column(
            children: [
              Text(describeTableError(error), textAlign: TextAlign.center),
              TextButton(
                onPressed: () => ref.invalidate(partyControllerProvider(campaignId)),
                child: Text(l.partyRetry),
              ),
            ],
          ),
          data: (members) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              rosterOf(members.where((m) => m.ownerUserId != null).toList()),
              if (_showNpcs && npcCount > 0)
                rosterOf(
                  members.where((m) => m.ownerUserId == null).toList(),
                  key: const Key('party-npc-roster'),
                ),
            ],
          ),
        ),
      ],
    );
    final columns = widget.columns;
    final actions = Column(
      key: const Key('party-actions-section'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          l.partyActionsTitle,
          padding: EdgeInsets.fromLTRB(4, columns == null ? 20 : 12, 4, 8),
        ),
        PartyActionBar(
          selectedCount: selected.length,
          onShortRest: () => rest(PartyRestKind.short, party),
          onLongRest: () => rest(PartyRestKind.long, party),
          onNewDay: () => newDay(party),
          onGrantLevel: () => grantLevel(party),
          onMessage: () => message(party),
          onClearSelection: () => setState(selected.clear),
          onEncounter: MediaQuery.sizeOf(context).width >= _encounterMinWidth ? openFight : null,
        ),
      ],
    );
    if (columns != null) return columns(roster, actions);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [roster, actions]);
  }
}

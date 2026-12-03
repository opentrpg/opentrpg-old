import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:opentrpg_core/core/router/app_router.dart' show AppRoutes;
import 'package:opentrpg_core/features/campaigns/ui/confirm_dialog.dart';
import 'package:opentrpg_core/features/maps/data/maps_repository.dart';
import 'package:opentrpg_core/features/maps/data/models.dart' show MapSummary;
import 'package:opentrpg_core/features/session/data/session_controllers.dart';
import 'package:opentrpg_core/features/session/ui/dm/message_composer.dart';
import 'package:opentrpg_core/features/session/ui/session_feedback.dart';

import '../dnd5e_routes.dart';
import '../l10n/dnd5e_l10n.dart';
import 'party_controller.dart';
import 'party_models.dart';

mixin PartyPanelActions<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  String get campaignId;

  final Set<String> selected = {};

  void toggle(String id) =>
      setState(() => selected.contains(id) ? selected.remove(id) : selected.add(id));

  Future<void> openFight() async {
    List<MapSummary> maps;
    try {
      maps = await ref.read(mapsRepositoryProvider).list(campaignId);
    } on Object {
      maps = const [];
    }
    if (!mounted) return;
    if (maps.isEmpty) {
      await context.push(Dnd5eRoutes.encounter(campaignId));
      return;
    }
    await context.push(AppRoutes.campaignTable(campaignId));
  }

  List<String> _selectedIn(List<PartyMember> party) =>
      selected.where((id) => party.any((m) => m.id == id)).toList();

  String _who(List<String> ids, List<PartyMember> party) => ids.isEmpty
      ? context.l5e.partyWhoAll(party.where((m) => m.ownerUserId != null).length)
      : ids.length == 1
      ? party.firstWhere((m) => m.id == ids.single).name
      : context.l5e.partyWhoCount(ids.length);

  Future<void> rest(PartyRestKind kind, List<PartyMember> party) async {
    final l = context.l5e;
    final ids = _selectedIn(party);
    final who = _who(ids, party);
    final confirmed = await confirmAction(
      context,
      title: l.partyRestTitle(kind.apiValue),
      message: l.partyRestConfirm(kind.apiValue, who),
      confirmLabel: l.partyRestConfirmButton,
    );
    if (!confirmed || !mounted) return;
    final done = await runTableAction(
      context,
      () => ref
          .read(partyControllerProvider(campaignId).notifier)
          .rest(kind, characterIds: ids.isEmpty ? null : ids),
      success: l.partyRestApplied(kind.apiValue, who),
    );
    if (done && mounted) setState(selected.clear);
  }

  Future<void> newDay(List<PartyMember> party) async {
    final l = context.l5e;
    final ids = _selectedIn(party);
    final who = _who(ids, party);
    final confirmed = await confirmAction(
      context,
      title: l.partyNewDayTitle,
      message: l.partyNewDayConfirm(who),
      confirmLabel: l.partyNewDayConfirmButton,
    );
    if (!confirmed || !mounted) return;
    final done = await runTableAction(
      context,
      () => ref
          .read(partyControllerProvider(campaignId).notifier)
          .newDay(characterIds: ids.isEmpty ? null : ids),
      success: l.partyNewDayDone(who),
    );
    if (done && mounted) setState(selected.clear);
  }

  Future<void> grantLevel(List<PartyMember> party) async {
    final l = context.l5e;
    final ids = _selectedIn(party);
    final who = _who(ids, party);
    final confirmed = await confirmAction(
      context,
      title: l.partyGrantLevelTitle,
      message: l.partyGrantLevelConfirm(who),
      confirmLabel: l.partyGrantLevelConfirmButton,
    );
    if (!confirmed || !mounted) return;
    final done = await runTableAction(
      context,
      () => ref
          .read(partyControllerProvider(campaignId).notifier)
          .grantLevel(characterIds: ids.isEmpty ? null : ids),
      success: l.partyGrantLevelDone(who),
    );
    if (done && mounted) setState(selected.clear);
  }

  Future<void> message(List<PartyMember> party) async {
    final players = [
      for (final m in party)
        if (m.ownerUserId != null) m,
    ];
    final message = await showMessageComposer(
      context,
      characters: [
        for (final m in players)
          (id: m.id, name: m.name, detail: memberClassesLabel(m, context.l5e)),
      ],
      initial: {
        for (final m in players)
          if (selected.contains(m.id)) m.id,
      },
    );
    if (message == null || !mounted) return;
    final l = context.l5e;
    await runTableAction(
      context,
      () => ref
          .read(messagesControllerProvider(campaignId).notifier)
          .send(characterIds: message.characterIds, body: message.body),
      success: message.characterIds.length == 1 ? l.partyMessageSent : l.partyMessagesSent,
    );
  }
}

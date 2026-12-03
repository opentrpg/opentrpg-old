import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/features/campaigns/ui/confirm_dialog.dart';
import 'package:opentrpg_core/features/session/ui/session_feedback.dart';
import 'package:opentrpg_core/core/ui/app_message.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../encounter_controller.dart';
import '../encounter_models.dart';
import 'add_combatant_dialogs.dart';
import 'attitude_controls.dart';
import 'combatant_sheet.dart';
import 'frame_dock_layout.dart';
import 'initiative_panel.dart';
import 'tool_rail.dart';

mixin FrameActions on FrameDockLayout {
  void selectCombatant(
    List<Combatant> visible,
    Combatant c,
    SelectMode mode, {
    required bool wide,
  }) {
    setState(() {
      switch (mode) {
        case SelectMode.single:
          selected
            ..clear()
            ..add(c.id);
          anchor = c.id;
        case SelectMode.toggle:
          selected.contains(c.id) ? selected.remove(c.id) : selected.add(c.id);
          anchor = c.id;
        case SelectMode.range:
          final ids = [for (final v in visible) v.id];
          final from = anchor == null ? -1 : ids.indexOf(anchor!);
          final to = ids.indexOf(c.id);
          if (from < 0) {
            selected.add(c.id);
            anchor = c.id;
          } else {
            selected.addAll(ids.sublist(math.min(from, to), math.max(from, to) + 1));
          }
      }
    });
    if (!wide && mode == SelectMode.single) openSheet(c.id);
  }

  void openSheet(String combatantId) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => FractionallySizedBox(
        heightFactor: 0.9,
        child: Consumer(
          builder: (context, ref, _) {
            final c = ref.watch(encounterControllerProvider(campaignId)).value?.byId(combatantId);
            if (c == null) return const SizedBox.shrink();
            return Column(
              children: [
                CombatantSheetHeader(combatant: c),
                Expanded(
                  child: CombatantSheetBody(
                    campaignId: campaignId,
                    combatant: c,
                    attitude: AttitudeSelector(campaignId: campaignId, combatant: c),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> editInitiativeOf(Combatant c) async {
    final result = await editInitiative(
      context,
      name: c.displayName,
      current: c.initiative,
      bonus: c.initiativeBonus,
    );
    if (result == null || !mounted) return;
    await runTableAction(context, () => controller.setInitiative(c.id, result.value));
  }

  Future<void> addCreature() async {
    final pick = await pickCreature(context, campaignId);
    if (pick == null || !mounted) return;
    await runTableAction(context, () => controller.addCreature(pick.index, count: pick.count));
  }

  Future<void> addGroup(Encounter encounter) async {
    final inFight = {for (final c in encounter.combatants) ?c.characterId};
    final ids = await pickGroup(context, campaignId: campaignId, inFight: inFight);
    if (ids == null || ids.isEmpty || !mounted) return;
    await runTableAction(context, () => controller.addCharacters(ids));
  }

  Future<void> rollInitiative(Encounter encounter) async {
    final l = context.l5e;
    final random = math.Random();
    final pending = [
      for (final c in encounter.combatants)
        if (c.initiative == null && (c.isCreature || c.isNpc)) c,
    ];
    if (pending.isEmpty) {
      final players = encounter.combatants.where((c) => c.initiative == null).length;
      showAppMessage(
        context,
        l.encounterRollMissing(players),
        key: const Key('encounter-all-rolled'),
      );
      return;
    }
    await runTableAction(context, () async {
      for (final c in pending) {
        await controller.setInitiative(c.id, random.nextInt(20) + 1 + c.initiativeBonus);
      }
    }, success: l.encounterRolled(pending.length));
  }

  Future<void> startCombat() async {
    setState(() {
      panelOverride = true;
      front(TableTool.initiative);
    });
    await runTableAction(context, controller.addParty);
  }

  Future<void> removeCombatant(Combatant c) async {
    final l = context.l5e;
    final confirmed = await confirmAction(
      context,
      title: l.encounterRemoveTitle,
      message: c.isCreature
          ? l.encounterRemoveCreature(c.displayName)
          : l.encounterRemoveCharacter(c.displayName),
      confirmLabel: l.encounterRemoveConfirm,
    );
    if (!confirmed || !mounted) return;
    await runTableAction(
      context,
      () => controller.remove(c.id),
      success: l.encounterRemoved(c.displayName),
    );
    if (mounted) setState(() => selected.remove(c.id));
  }

  Future<void> endCombat() async {
    final l = context.l5e;
    final confirmed = await confirmAction(
      context,
      title: l.encounterEnd,
      message: l.encounterEndMessage,
      confirmLabel: l.encounterEndConfirm,
    );
    if (!confirmed || !mounted) return;
    await runTableAction(context, controller.end, success: l.encounterEnded);
    if (mounted) setState(selected.clear);
  }

  Future<void> addMember(String characterId) =>
      runTableAction(context, () => controller.addCharacter(characterId));
}

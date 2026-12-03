import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/ui/app_message.dart';

import '../../../i18n/glossary.dart';
import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import 'combat_support.dart';
import 'panel/panel_effects.dart';
import 'panel/panel_rows.dart';
import 'panels/arcane_recovery_dialog.dart';
import 'panels/panel_support.dart';
import 'resources_section.dart' show regularSlots;

enum SlotRecovery {
  arcane(classIndex: 'wizard', rowId: 'arcane-recovery', panelKey: 'arcaneRecovery'),
  natural(classIndex: 'druid', rowId: 'natural-recovery');

  const SlotRecovery({required this.classIndex, required this.rowId, this.panelKey});

  final String classIndex;
  final String rowId;
  final String? panelKey;

  String labelOf(Dnd5eLocalizations l) => this == arcane ? l.recoveryArcane : l.recoveryNatural;
}

class SlotRecoveryPlan {
  const SlotRecoveryPlan({
    required this.recovery,
    required this.budget,
    required this.maxLevel,
    required this.fromServer,
  });

  final SlotRecovery recovery;
  final int budget;
  final int maxLevel;
  final bool fromServer;

  Future<void> use(WidgetRef ref, CharacterDetail character, List<int> slotLevels) {
    final controller = panelController(ref, character);
    if (fromServer) {
      return controller.runClassAction(recovery.classIndex, recovery.rowId, {
        'slotLevels': slotLevels,
      }, title: featureLabel(recovery.rowId));
    }
    return controller.arcaneRecovery(slotLevels);
  }
}

ActionRow? _serverRow(CharacterDetail character, SlotRecovery recovery) {
  final rows = character.combat.serverPanelOf(recovery.classIndex)?.rows ?? const <PanelRow>[];
  for (final row in rows) {
    if (row is ActionRow &&
        row.id == recovery.rowId &&
        row.effects.any((e) => e.kind == PanelEffectKind.recoverSlots)) {
      return row;
    }
  }
  return null;
}

SlotRecoveryPlan? _serverPlan(ActionRow row, SlotRecovery recovery) {
  if (!row.available) return null;
  final effect = row.effects.firstWhere((e) => e.kind == PanelEffectKind.recoverSlots);
  return SlotRecoveryPlan(
    recovery: recovery,
    budget: effect.budget ?? 0,
    maxLevel: effect.maxSlotLevel ?? 9,
    fromServer: true,
  );
}

SlotRecoveryPlan? _legacyPlan(CharacterDetail character, SlotRecovery recovery) {
  final key = recovery.panelKey;
  final panel = key == null ? null : character.combat.panelOf(recovery.classIndex);
  if (key == null || panel == null) return null;
  final resource = findResource(character, recovery.rowId);
  final data = panelMap(panel.data[key]);
  final available = resource != null
      ? remainingOf(resource) > 0
      : data.isNotEmpty && data['used'] != true;
  if (!available) return null;
  return SlotRecoveryPlan(
    recovery: recovery,
    budget: panelInt(data['slotLevelsRecoverable']) ?? (panel.level + 1) ~/ 2,
    maxLevel: 5,
    fromServer: false,
  );
}

SlotRecoveryPlan? slotRecoveryPlan(CharacterDetail character, SlotRecovery recovery) {
  final row = _serverRow(character, recovery);
  final plan = row == null ? _legacyPlan(character, recovery) : _serverPlan(row, recovery);
  if (plan == null) return null;
  final spent = regularSlots(character).any((s) => s.level <= plan.maxLevel && s.used > 0);
  return spent ? plan : null;
}

bool showRecoveryReminder(BuildContext context, WidgetRef ref, CharacterDetail character) {
  for (final recovery in SlotRecovery.values) {
    final plan = slotRecoveryPlan(character, recovery);
    if (plan == null) continue;
    final l = context.l5e;
    final label = recovery.labelOf(l);
    showAppMessage(
      context,
      l.recoveryReminderPrompt(label),
      key: const Key('recovery-reminder'),
      action: SnackBarAction(
        label: l.recoveryReminderUse,
        onPressed: () async {
          final levels = await showDialog<List<int>>(
            context: context,
            builder: (_) => ArcaneRecoveryDialog(
              slots: regularSlots(character),
              budget: plan.budget,
              maxLevel: plan.maxLevel,
              title: label,
            ),
          );
          if (levels == null || levels.isEmpty || !context.mounted) return;
          await runCombat(
            context,
            () => plan.use(ref, character, levels),
            success: l.recoveryReminderApplied(label),
          );
        },
      ),
    );
    return true;
  }
  return false;
}

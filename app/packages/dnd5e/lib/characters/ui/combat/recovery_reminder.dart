import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/ui/app_message.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import 'combat_support.dart';
import 'panels/panel_support.dart';
import 'panels/wizard.dart' show ArcaneRecoveryDialog;
import 'resources_section.dart' show regularSlots;

enum SlotRecovery {
  arcane(
    classIndex: 'wizard',
    panelKey: 'arcaneRecovery',
    resourceKey: 'arcane-recovery',
    resourceName: 'arcane recovery',
    resourceNameEs: 'recuperación arcana',
    action: 'arcane-recovery',
  ),
  natural(
    classIndex: 'druid',
    panelKey: 'naturalRecovery',
    resourceKey: 'natural-recovery',
    resourceName: 'natural recovery',
    resourceNameEs: 'recuperación natural',
    action: 'natural-recovery',
  );

  const SlotRecovery({
    required this.classIndex,
    required this.panelKey,
    required this.resourceKey,
    required this.resourceName,
    required this.resourceNameEs,
    required this.action,
  });

  final String classIndex;

  final String panelKey;
  final String resourceKey;
  final String resourceName;
  final String resourceNameEs;

  final String action;

  String labelOf(Dnd5eLocalizations l) => this == arcane ? l.recoveryArcane : l.recoveryNatural;

  Future<void> use(WidgetRef ref, CharacterDetail character, List<int> slotLevels) {
    final controller = panelController(ref, character);
    return this == arcane
        ? controller.arcaneRecovery(slotLevels)
        : controller.naturalRecovery(slotLevels);
  }
}

int? slotRecoveryBudget(CharacterDetail character, SlotRecovery recovery) {
  final panel = character.combat.panelOf(recovery.classIndex);
  if (panel == null) return null;
  final resource =
      findResource(character, recovery.resourceKey, recovery.resourceName) ??
      findResource(character, recovery.resourceKey, recovery.resourceNameEs);
  final data = panelMap(panel.data[recovery.panelKey]);
  final available = resource != null
      ? remainingOf(resource) > 0
      : data.isNotEmpty && data['used'] != true;
  if (!available) return null;
  final spent = regularSlots(character).any((s) => s.level <= 5 && s.used > 0);
  if (!spent) return null;
  return panelInt(data['slotLevelsRecoverable']) ?? (panel.level + 1) ~/ 2;
}

int? arcaneRecoveryBudget(CharacterDetail character) =>
    slotRecoveryBudget(character, SlotRecovery.arcane);

int? naturalRecoveryBudget(CharacterDetail character) =>
    slotRecoveryBudget(character, SlotRecovery.natural);

bool showRecoveryReminder(BuildContext context, WidgetRef ref, CharacterDetail character) {
  for (final recovery in SlotRecovery.values) {
    final budget = slotRecoveryBudget(character, recovery);
    if (budget == null) continue;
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
            builder: (_) =>
                ArcaneRecoveryDialog(character: character, budget: budget, title: label),
          );
          if (levels == null || levels.isEmpty || !context.mounted) return;
          await runCombat(
            context,
            () => recovery.use(ref, character, levels),
            success: l.recoveryReminderApplied(label),
          );
        },
      ),
    );
    return true;
  }
  return false;
}

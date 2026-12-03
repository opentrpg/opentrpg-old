import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/theme/icons.dart';

import '../../../../i18n/glossary.dart';
import '../../../../l10n/dnd5e_l10n.dart';
import '../combat_rows.dart';
import '../combat_support.dart';
import '../resources_section.dart' show regularSlots;
import 'arcane_recovery_dialog.dart';
import 'panel_support.dart';

class ArcaneRecoveryRow extends ConsumerWidget {
  const ArcaneRecoveryRow({super.key, required this.panel});

  final ClassPanelContext panel;

  Future<void> _arcaneRecovery(BuildContext context, WidgetRef ref, int budget) async {
    final l = context.l5e;
    final levels = await showDialog<List<int>>(
      context: context,
      builder: (_) => ArcaneRecoveryDialog(slots: regularSlots(panel.character), budget: budget),
    );
    if (levels == null || levels.isEmpty || !context.mounted) return;
    await runCombat(
      context,
      () => panelController(ref, panel.character).arcaneRecovery(levels),
      success: l.arcaneRecoveryApplied,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final recovery = panelMap(panel.panel.data['arcaneRecovery']);
    final recovered = recovery['used'] == true || (panelInt(recovery['used']) ?? 0) > 0;
    final budget = panelInt(recovery['slotLevelsRecoverable']) ?? (panel.panel.level + 1) ~/ 2;
    return CombatActionRow(
      icon: AppIcons.spellbook,
      title: featureLabel('arcane-recovery'),
      original: featureOriginal('arcane-recovery'),
      cost: recovered ? l.arcaneRecoveryUsed : l.arcaneRecoveryPerDay,
      subtitle: l.arcaneRecoveryDescription(budget),
      info: const FeatureInfoButton(index: 'arcane-recovery'),
      action: FilledButton.tonal(
        key: const Key('arcane-recovery'),
        style: tonalButtonStyle(context),
        onPressed: panel.canEdit && !recovered ? () => _arcaneRecovery(context, ref, budget) : null,
        child: Text(
          recovered ? l.arcaneRecoveryButtonUsed : l.arcaneRecoveryButton,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}

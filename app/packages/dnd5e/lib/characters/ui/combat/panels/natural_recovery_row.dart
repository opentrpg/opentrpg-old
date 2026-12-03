import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/theme/icons.dart';

import '../../../../i18n/glossary.dart';
import '../../../../l10n/dnd5e_l10n.dart';
import '../combat_rows.dart';
import '../combat_support.dart';
import '../recovery_reminder.dart';
import 'panel_support.dart';
import 'wizard.dart' show ArcaneRecoveryDialog;

class NaturalRecoveryRow extends ConsumerWidget {
  const NaturalRecoveryRow({super.key, required this.panel});

  final ClassPanelContext panel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final c = panel.character;
    final recovery = panelMap(panel.panel.data['naturalRecovery']);
    final recovered = recovery['used'] == true;
    final budget = panelInt(recovery['slotLevelsRecoverable']) ?? (panel.level + 1) ~/ 2;

    Future<void> naturalRecovery() async {
      final levels = await showDialog<List<int>>(
        context: context,
        builder: (_) => ArcaneRecoveryDialog(
          character: c,
          budget: naturalRecoveryBudget(c) ?? budget,
          title: SlotRecovery.natural.labelOf(l),
        ),
      );
      if (levels == null || levels.isEmpty || !context.mounted) return;
      await runCombat(
        context,
        () => SlotRecovery.natural.use(ref, c, levels),
        success: l.naturalRecoveryApplied,
      );
    }

    return CombatActionRow(
      icon: AppIcons.druid,
      title: featureLabel('natural-recovery'),
      original: featureOriginal('natural-recovery'),
      cost: recovered ? l.naturalRecoveryUsed : l.naturalRecoveryPerDay,
      subtitle: l.naturalRecoveryDescription(budget),
      info: const FeatureInfoButton(index: 'natural-recovery'),
      action: FilledButton.tonal(
        key: const Key('natural-recovery'),
        style: tonalButtonStyle(context),
        onPressed: panel.canEdit && !recovered ? naturalRecovery : null,
        child: Text(
          recovered ? l.naturalRecoveryButtonUsed : l.naturalRecoveryButton,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/theme/icons.dart';

import '../../../../l10n/dnd5e_l10n.dart';
import '../../../../ui/action_type.dart';
import '../../../models.dart';
import '../combat_rows.dart';
import 'panel_support.dart';

class MonkKiActionRow extends ConsumerWidget {
  const MonkKiActionRow({
    super.key,
    required this.panel,
    required this.ki,
    required this.actionKey,
    required this.title,
    this.original,
    required this.icon,
    required this.subtitle,
    required this.success,
  });

  final ClassPanelContext panel;
  final CharacterResource? ki;
  final String actionKey;
  final String title;
  final String? original;
  final AppIcons icon;
  final String subtitle;
  final String success;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final ki = this.ki;
    return CombatActionRow(
      icon: icon,
      title: title,
      original: original,
      actionKind: ActionKind.bonusAction,
      cost: l.monkKiCost,
      subtitle: subtitle,
      action: FilledButton.tonalIcon(
        key: Key(actionKey),
        style: tonalButtonStyle(context),
        onPressed: panel.canEdit && ki != null && remainingOf(ki) > 0
            ? () => spendClassResource(context, ref, panel.character, ki, success: success)
            : null,
        icon: AppIcon(icon, size: 18),
        label: Text(l.monkUse),
      ),
    );
  }
}

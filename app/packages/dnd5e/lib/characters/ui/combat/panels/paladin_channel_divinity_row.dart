import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/theme/icons.dart';

import '../../../../i18n/glossary.dart';
import '../../../../l10n/dnd5e_l10n.dart';
import '../../../../ui/action_type.dart';
import '../combat_rows.dart';
import '../combat_support.dart';
import 'panel_support.dart';

class PaladinChannelDivinityRow extends ConsumerWidget {
  const PaladinChannelDivinityRow({super.key, required this.panel});

  final ClassPanelContext panel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final c = panel.character;
    final channel = panelUses(panel.panel.data['channelDivinity']);
    final left = channel.max - channel.used;

    Future<void> use() async {
      final resource = findResource(c, 'channel-divinity', 'channel divinity');
      if (resource == null) {
        showCombatMessage(context, l.paladinChannelMissing);
        return;
      }
      await runCombat(
        context,
        () => panelController(ref, c).spendResource(resource.id),
        success: l.paladinChannelSpent,
      );
    }

    return CombatActionRow(
      icon: AppIcons.sparkles,
      title: featureLabel('channel-divinity'),
      original: featureOriginal('channel-divinity'),
      actionKind: ActionKind.action,
      cost: l.paladinChannelUses(left, channel.max),
      costKey: const Key('channel-uses'),
      subtitle: l.paladinChannelDescription,
      info: const FeatureInfoButton(index: 'channel-divinity'),
      action: FilledButton.tonalIcon(
        key: const Key('channel-divinity'),
        style: tonalButtonStyle(context),
        onPressed: panel.canEdit && left > 0 ? use : null,
        icon: const AppIcon(AppIcons.sparkles, size: 18),
        label: Text(l.paladinChannelButton),
      ),
    );
  }
}

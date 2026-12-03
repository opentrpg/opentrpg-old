import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/motion/flames.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/ui/app_message.dart';

import '../../../../i18n/glossary.dart';
import '../../../../l10n/dnd5e_l10n.dart';
import '../combat_rows.dart';
import '../combat_support.dart';
import '../combat_state.dart';
import 'panel_support.dart';

class RecklessAttackRow extends ConsumerWidget {
  const RecklessAttackRow({super.key, required this.panel});

  final ClassPanelContext panel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final id = panel.character.id;
    final reckless = ref.watch(recklessControllerProvider(id));
    final set = ref.read(recklessControllerProvider(id).notifier).set;
    final row = FlameBorder(
      key: const Key('reckless-flames'),
      active: reckless,
      child: CombatActionRow(
        key: const Key('reckless-attack'),
        icon: AppIcons.bolt,
        title: featureLabel('reckless-attack'),
        original: featureOriginal('reckless-attack'),
        subtitle: l.recklessAttackDescription,
        info: const FeatureInfoButton(index: 'reckless-attack'),
        action: reckless
            ? OutlinedButton(
                key: const Key('reckless-toggle'),
                onPressed: () => set(false),
                child: Text(l.recklessAttackEnd, maxLines: 1, overflow: TextOverflow.ellipsis),
              )
            : FilledButton.tonalIcon(
                key: const Key('reckless-toggle'),
                style: tonalButtonStyle(context),
                onPressed: panel.canEdit
                    ? () {
                        set(true);
                        showAppMessage(
                          context,
                          l.recklessAttackWarning,
                          key: const Key('reckless-message'),
                        );
                      }
                    : null,
                icon: const AppIcon(AppIcons.bolt, size: 18),
                label: Text(l.recklessAttackStart, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
      ),
    );
    if (!reckless) return row;
    final tokens = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        row,
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
          child: Row(
            key: const Key('reckless-warning'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.warning_amber_rounded, size: 18, color: tokens.blood),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l.recklessAttackWarning,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: tokens.blood),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

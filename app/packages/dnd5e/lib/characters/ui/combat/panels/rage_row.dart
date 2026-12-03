import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/motion/flames.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';

import '../../../../i18n/glossary.dart';
import '../../../../l10n/dnd5e_l10n.dart';
import '../../../../ui/action_type.dart';
import '../combat_rows.dart';
import '../combat_state.dart';
import '../combat_support.dart';
import 'panel_support.dart';

class RageRow extends ConsumerWidget {
  const RageRow({super.key, required this.panel});

  final ClassPanelContext panel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l = context.l5e;
    final tokens = context.tokens;
    final c = panel.character;
    final data = panel.panel.data;
    final uses = panelUses(data['rageUses']);
    final bonus = panelInt(data['rageDamageBonus']) ?? 0;
    final rage = ref.watch(rageControllerProvider(c.id));
    final rageController = ref.read(rageControllerProvider(c.id).notifier);
    final remaining = uses.max - uses.used;
    final numbers = numericStyle(theme.textTheme.bodyMedium);

    Future<void> startRage() async {
      final done = await runCombat(
        context,
        () => panelController(ref, c).rage(),
        success: l.rageActivated,
      );
      if (done) rageController.start();
    }

    void nextRound() {
      rageController.nextRound();
      ref.read(recklessControllerProvider(c.id).notifier).set(false);
    }

    return FlameBorder(
      key: const Key('rage-flames'),
      active: rage.active,
      child: CombatActionRow(
        icon: AppIcons.flame,
        title: featureLabel('rage'),
        original: featureOriginal('rage'),
        actionKind: ActionKind.bonusAction,
        cost: l.rageUses(remaining, uses.max),
        costKey: const Key('rage-uses'),
        subtitle: l.rageDescription(bonus),
        info: const FeatureInfoButton(index: 'rage'),
        action: rage.active
            ? null
            : FilledButton.icon(
                key: const Key('rage-start'),
                onPressed: panel.canEdit && remaining > 0 ? startRage : null,
                icon: const AppIcon(AppIcons.flame, size: 18),
                label: Text(remaining > 0 ? l.rageStart : l.rageStartNoUses),
              ),
        details: [
          if (rage.active)
            Container(
              key: const Key('rage-active'),
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: tokens.ember.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.rageActive, style: theme.textTheme.titleSmall),
                  Text(l.rageDamageBonus(bonus), style: numbers),
                  Text(
                    l.rageRoundsLeft(rage.roundsLeft),
                    key: const Key('rage-rounds'),
                    style: numbers,
                  ),
                ],
              ),
            ),
        ],
        actions: [
          if (rage.active) ...[
            OutlinedButton(
              key: const Key('rage-next-round'),
              onPressed: nextRound,
              child: Text(l.rageNextRound),
            ),
            OutlinedButton(
              key: const Key('rage-end'),
              onPressed: rageController.end,
              child: Text(l.rageEnd),
            ),
          ],
        ],
      ),
    );
  }
}

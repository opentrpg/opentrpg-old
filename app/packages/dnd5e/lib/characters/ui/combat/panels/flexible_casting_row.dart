import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/ui/arrow_text.dart';

import '../../../../i18n/glossary.dart';
import '../../../../l10n/dnd5e_l10n.dart';
import '../../../../ui/action_type.dart';
import '../../../models.dart';
import '../combat_rows.dart';
import '../combat_support.dart';
import '../resources_section.dart' show regularSlots;
import 'panel_support.dart';

const sorcerySlotCost = {1: 2, 2: 3, 3: 5, 4: 6, 5: 7};

class FlexibleCastingRow extends ConsumerWidget {
  const FlexibleCastingRow({super.key, required this.panel, required this.points});

  final ClassPanelContext panel;
  final CharacterResource? points;

  Future<void> _slotToPoints(
    BuildContext context,
    WidgetRef ref,
    CharacterResource points,
    int level,
  ) async {
    final controller = panelController(ref, panel.character);
    await runCombat(context, () async {
      await controller.spendSpellSlot(level);
      await controller.restoreResource(points.id, amount: level);
    }, success: context.l5e.flexibleCastingSlotConverted(level));
  }

  Future<void> _pointsToSlot(
    BuildContext context,
    WidgetRef ref,
    CharacterResource points,
    int level,
  ) async {
    final cost = sorcerySlotCost[level]!;
    final controller = panelController(ref, panel.character);
    await runCombat(context, () async {
      await controller.spendResource(points.id, amount: cost);
      await controller.restoreSpellSlot(level);
    }, success: context.l5e.flexibleCastingPointsConverted(cost, level));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l = context.l5e;
    final points = this.points;
    final remaining = remainingOf(points);
    final slots = regularSlots(panel.character);
    final canConvert = panel.canEdit && points != null && points.max > 0;
    return CombatActionRow(
      icon: AppIcons.sparkles,
      title: featureLabel('flexible-casting'),
      original: featureOriginal('flexible-casting'),
      actionKind: ActionKind.bonusAction,
      subtitle: l.flexibleCastingDescription,
      info: const FeatureInfoButton(index: 'font-of-magic'),
      details: [
        ArrowText(l.flexibleCastingSlotToPoints, style: theme.textTheme.labelLarge),
        if (slots.every((s) => s.used >= s.max))
          Text(l.flexibleCastingNoSlots, style: theme.textTheme.bodySmall),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final slot in slots)
              if (slot.used < slot.max)
                ActionChip(
                  key: Key('sorcerer-slot-to-points-${slot.level}'),
                  label: ArrowText(l.flexibleCastingSlotChip(slot.level)),
                  onPressed: canConvert && points.used >= slot.level
                      ? () => _slotToPoints(context, ref, points, slot.level)
                      : null,
                ),
          ],
        ),
        const SizedBox(height: 8),
        ArrowText(l.flexibleCastingPointsToSlot, style: theme.textTheme.labelLarge),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final slot in slots)
              if (sorcerySlotCost.containsKey(slot.level))
                ActionChip(
                  key: Key('sorcerer-points-to-slot-${slot.level}'),
                  label: ArrowText(
                    l.flexibleCastingPointsChip(sorcerySlotCost[slot.level]!, slot.level),
                  ),
                  onPressed:
                      canConvert && slot.used > 0 && remaining >= sorcerySlotCost[slot.level]!
                      ? () => _pointsToSlot(context, ref, points, slot.level)
                      : null,
                ),
          ],
        ),
      ],
    );
  }
}

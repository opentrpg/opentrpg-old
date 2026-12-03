import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/features/desktop/data/desktop_workspace.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import 'combat_controller.dart';
import 'combat_rows.dart';
import 'combat_support.dart';
import 'resources_data.dart';
import 'wide_slot_row.dart';

class SpellSlotsSection extends ConsumerWidget {
  const SpellSlotsSection({super.key, required this.character, required this.canEdit});

  final CharacterDetail character;
  final bool canEdit;

  Future<void> _spend(BuildContext context, WidgetRef ref, int level, SpellSlot slot) async {
    if (slot.used >= slot.max) {
      final l = context.l5e;
      showCombatMessage(
        context,
        level == 0 ? l.resourcesNoPactSlots : l.resourcesNoSlotsLevel(level),
      );
      return;
    }
    await runCombat(context, () => combatController(ref, character).spendSpellSlot(level));
  }

  Future<void> _restore(BuildContext context, WidgetRef ref, int level, SpellSlot slot) async {
    if (slot.used <= 0) return;
    await runCombat(context, () => combatController(ref, character).restoreSpellSlot(level));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final slots = regularSlots(character);
    final pact = pactSlotsOf(character);
    if (slots.isEmpty && pact == null) return const SizedBox.shrink();
    final wide = CombatWide.of(context);
    final computer = ref.watch(desktopUiProvider);

    Widget pips(String key, String label, int level, SpellSlot slot) => PipRow(
      key: Key('$key-pips'),
      total: slot.max,
      filled: slot.max - slot.used,
      color: context.tokens.arcane,
      semanticLabel: l.resourcesSlotsAvailable(label, slot.max - slot.used, slot.max),
      onTap: canEdit ? () => _spend(context, ref, level, slot) : null,
      onLongPress: canEdit ? () => _restore(context, ref, level, slot) : null,
      onSecondaryTap: canEdit ? () => _restore(context, ref, level, slot) : null,
    );

    Widget row(
      String key,
      String label,
      int level,
      SpellSlot slot, {
      String? subtitle,
      Widget? info,
    }) => wide
        ? WideSlotRow(
            key: Key(key),
            label: label,
            count: '${slot.max - slot.used} / ${slot.max}',
            countKey: Key('$key-count'),
            subtitle: subtitle,
            info: info,
            pips: pips(key, label, level, slot),
          )
        : CombatActionRow(
            key: Key(key),
            icon: AppIcons.blockUses,
            iconColor: context.tokens.arcane,
            title: label,
            cost: '${slot.max - slot.used} / ${slot.max}',
            subtitle: subtitle,
            info: info,
            action: pips(key, label, level, slot),
          );

    return CombatGroup(
      key: const Key('combat-slots'),
      title: l.resourcesSlotsTitle,
      children: [
        for (final slot in slots)
          row('combat-slot-${slot.level}', l.resourcesSlotLevel(slot.level), slot.level, slot),
        if (pact != null)
          row(
            'combat-pact-slots',
            pact.level > 0 ? l.resourcesPactLevel(pact.level) : l.resourcesPact,
            0,
            pact,
            subtitle: l.resourcesPactRecovery,
            info: const FeatureInfoButton(index: 'pact-magic'),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(
            computer ? l.resourcesSlotsHintDesktop : l.resourcesSlotsHintTouch,
            key: const Key('combat-slots-hint'),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/motion/flash.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/features/dice/ui/dice_sheet.dart';

import '../../../../i18n/glossary.dart';
import '../../../../l10n/dnd5e_l10n.dart';
import '../combat_rows.dart';
import '../combat_support.dart';
import 'panel_support.dart';
import 'smite_damage.dart';
import 'smite_dialog.dart';

class DivineSmiteRow extends ConsumerStatefulWidget {
  const DivineSmiteRow({super.key, required this.panel});

  final ClassPanelContext panel;

  @override
  ConsumerState<DivineSmiteRow> createState() => _DivineSmiteRowState();
}

class _DivineSmiteRowState extends ConsumerState<DivineSmiteRow> {
  int? _smiteLevel;
  int _smites = 0;

  Future<void> _smite(int level) async {
    String? dice;
    final done = await runCombat(context, () async {
      dice = await panelController(ref, widget.panel.character).divineSmite(level);
    });
    if (!done || !mounted) return;
    setState(() => _smites++);
    final base = dice ?? '';
    final roll = await showDialog<({String damage, bool critical})>(
      context: context,
      builder: (_) => SmiteDialog(base: base),
    );
    if (roll != null && mounted) {
      final l = context.l5e;
      await rollAndShow(
        context,
        roll.damage,
        label: roll.critical ? l.divineSmiteRollLabelCritical : l.divineSmiteRollLabel,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l5e;
    final smite = panelMap(widget.panel.panel.data['divineSmite']);
    final slots = [
      for (final e in (smite['slotsByLevel'] as List? ?? const []))
        if (e is Map)
          SmiteSlot(
            level: panelInt(e['level']) ?? 0,
            available: panelInt(e['available']) ?? 0,
            dice: smiteDice(e['extraDice']),
          ),
    ].where((s) => s.available > 0).toList();
    final selected = slots.where((s) => s.level == _smiteLevel).firstOrNull ?? slots.firstOrNull;
    return RadialFlash(
      key: const Key('smite-flash'),
      trigger: _smites == 0 ? null : _smites,
      child: CombatActionRow(
        icon: AppIcons.sun,
        title: featureLabel('divine-smite'),
        original: featureOriginal('divine-smite'),
        cost: selected == null ? null : l.divineSmiteSlot(selected.level),
        subtitle: slots.isEmpty ? l.divineSmiteNoSlots : l.divineSmiteDescription,
        info: const FeatureInfoButton(index: 'divine-smite'),
        action: selected == null
            ? null
            : FilledButton.icon(
                key: const Key('smite-confirm'),
                onPressed: widget.panel.canEdit ? () => _smite(selected.level) : null,
                icon: const AppIcon(AppIcons.sun, size: 18),
                label: Text(l.divineSmiteConfirm),
              ),
        details: [
          if (selected != null) ...[
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final slot in slots)
                  ChoiceChip(
                    key: Key('smite-level-${slot.level}'),
                    label: Text(l.divineSmiteLevelChip(slot.level, slot.available)),
                    selected: slot.level == selected.level,
                    onSelected: (_) => setState(() => _smiteLevel = slot.level),
                  ),
              ],
            ),
            Text(
              l.divineSmiteExtraDice(selected.dice),
              key: const Key('smite-dice'),
              style: theme.textTheme.titleSmall,
            ),
          ],
        ],
      ),
    );
  }
}

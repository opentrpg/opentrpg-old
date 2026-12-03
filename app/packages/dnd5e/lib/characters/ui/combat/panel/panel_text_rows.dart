import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/motion/flash.dart';

import '../../../../l10n/dnd5e_l10n.dart';
import '../../../domain/character_format.dart';
import 'critical_damage_roll.dart';
import 'panel_choice.dart';
import 'panel_context.dart';
import 'panel_effects.dart';
import 'panel_frame.dart';
import 'panel_row_widgets.dart';
import 'panel_rows.dart';
import 'spell_extra_damage.dart';

Iterable<String> _concentrationSpells(ActionRow row) => [
  for (final e in row.effects)
    if (e.kind == PanelEffectKind.concentrate && e.spell != null) e.spell!,
];

Iterable<String> _markedSpells(ActionRow row) =>
    _concentrationSpells(row).where(spellExtraDamage.containsKey);

List<Widget> _modifierLines(BuildContext context, ActionRow row) {
  final l = context.l5e;
  return [
    for (final (i, m) in [for (final e in row.effects) ...e.modifiers].indexed)
      Text(switch (m.kind) {
        PanelModifierKind.damageBonus => l.panelModifierDamage(formatModifier(m.value)),
        PanelModifierKind.attackBonus => l.panelModifierAttack(formatModifier(m.value)),
      }, key: Key('${row.id}-modifier-$i')),
  ];
}

class ActionRowView extends StatefulWidget {
  const ActionRowView({super.key, required this.row, required this.panel});

  final ActionRow row;
  final PanelContext panel;

  @override
  State<ActionRowView> createState() => _ActionRowViewState();
}

class _ActionRowViewState extends State<ActionRowView> {
  int _flashes = 0;

  Future<void> _use() async {
    final row = widget.row;
    if (!row.needsChoice) {
      await widget.panel.run(row, const {});
      return;
    }
    final burst = row.effects.any((e) => e.kind == PanelEffectKind.spendSlotForDice);
    await runChoiceAction(
      context,
      row,
      widget.panel,
      onDone: burst
          ? () {
              if (mounted) setState(() => _flashes++);
            }
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final row = widget.row;
    final panel = widget.panel;
    final frame = PanelFrame(
      row: row,
      panel: panel,
      title: panel.titleOf(row),
      cost: usesText(context, row.costUses ?? row.uses),
      details: [
        if (row.active) Text(context.l5e.panelActive, key: Key('${row.id}-active')),
        if (row.active) ..._modifierLines(context, row),
        for (final spell in _markedSpells(row))
          CriticalDamageRoll(
            expression: spellExtraDamage[spell]!,
            label: panel.titleOf(row),
            keyPrefix: row.id,
          ),
      ],
      action: FilledButton(
        key: Key('${row.id}-use'),
        onPressed: panel.canEdit && row.available ? _use : null,
        child: Text(row.label),
      ),
      actions: [
        for (final spell in _concentrationSpells(row)) ?panel.spellInfo?.call(spell),
        if (row.active && row.endable)
          OutlinedButton(
            key: Key('${row.id}-end'),
            onPressed: panel.canEdit ? () => panel.run(row, const {'end': true}) : null,
            child: Text(context.l5e.panelEnd),
          ),
      ],
    );
    if (!row.effects.any((e) => e.kind == PanelEffectKind.spendSlotForDice)) return frame;
    return RadialFlash(
      key: Key('${row.id}-flash'),
      trigger: _flashes == 0 ? null : _flashes,
      child: frame,
    );
  }
}

class NoteRowView extends StatelessWidget {
  const NoteRowView({super.key, required this.row, required this.panel});

  final NoteRow row;
  final PanelContext panel;

  @override
  Widget build(BuildContext context) {
    final values = row.values;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(row.text, key: Key('${row.id}-text')),
          if (values != null)
            for (final entry in values.entries)
              Text(
                '${row.valueLabels?[entry.key] ?? entry.key}: ${entry.value}',
                key: Key('${row.id}-value-${entry.key}'),
              ),
        ],
      ),
    );
  }
}

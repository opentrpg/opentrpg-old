import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/ui/arrow_text.dart';

import '../../../../l10n/dnd5e_l10n.dart';
import 'panel_context.dart';
import 'panel_frame.dart';
import 'panel_row_widgets.dart';
import 'panel_rows.dart';
import 'panel_stripe.dart';

class HitPointCastRowView extends StatelessWidget {
  const HitPointCastRowView({super.key, required this.row, required this.panel});

  final HitPointCastRow row;
  final PanelContext panel;

  Future<void> _confirm(BuildContext context, CastLevel level) async {
    final cast = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => CastConfirmSheet(row: row, level: level, panel: panel),
    );
    if (cast == true && context.mounted) await panel.run(row, {'slotLevel': level.level});
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final tokens = context.tokens;
    final from = row.fromLevel;
    if (row.levels.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Text(from == null ? '' : l.panelCastFrom(from), key: Key('${row.id}-from')),
      );
    }
    final left = row.uses?.remaining ?? 0;
    final hp = panel.hitPoints ?? 0;
    return PanelFrame(
      row: row,
      panel: panel,
      cost: usesText(context, row.uses),
      details: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final level in row.levels)
              OutlinedButton(
                key: Key('${row.id}-level-${level.level}'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: tokens.bloodText,
                  side: BorderSide(color: tokens.blood),
                ),
                onPressed: panel.canEdit && left > 0 && hp > level.hitPoints
                    ? () => _confirm(context, level)
                    : null,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l.panelCastLevel(level.level)),
                    Text(l.panelCastCost(level.hitPoints)),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class CastConfirmSheet extends StatefulWidget {
  const CastConfirmSheet({super.key, required this.row, required this.level, required this.panel});

  final HitPointCastRow row;
  final CastLevel level;
  final PanelContext panel;

  @override
  State<CastConfirmSheet> createState() => _CastConfirmSheetState();
}

class _CastConfirmSheetState extends State<CastConfirmSheet> {
  String? _spell;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final theme = Theme.of(context);
    final level = widget.level;
    final hp = widget.panel.hitPoints ?? 0;
    final uses = widget.row.uses?.remaining ?? 0;
    final spells = [
      for (final s in widget.panel.castSpells)
        if (s.level == level.level) s.name,
    ];
    final title = [?_spell, l.panelCastLevel(level.level)].join(' · ');
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (spells.isNotEmpty) ...[
              Text(l.panelCastSpell, style: theme.textTheme.labelLarge),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (i, name) in spells.indexed)
                    ChoiceChip(
                      key: Key('cast-spell-$i'),
                      label: Text(name),
                      selected: _spell == name,
                      onSelected: (on) => setState(() => _spell = on ? name : null),
                    ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            PanelStripe(
              tone: StripeTone.active,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            key: const Key('cast-title'),
                            style: theme.textTheme.titleMedium,
                          ),
                          ArrowText(
                            l.panelCastSummary(hp, hp - level.hitPoints, uses, uses - 1),
                            key: const Key('cast-summary'),
                          ),
                        ],
                      ),
                    ),
                    FilledButton(
                      key: const Key('cast-confirm'),
                      onPressed: () => Navigator.of(context).pop(true),
                      child: Text(l.panelCastConfirm),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

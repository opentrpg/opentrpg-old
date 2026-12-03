import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/theme/typography.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../encounter_models.dart';
import 'combatant_avatar.dart';
import 'combatant_labels.dart';

class AttitudeFilter extends StatelessWidget {
  const AttitudeFilter({
    super.key,
    required this.combatants,
    required this.value,
    required this.onChanged,
    this.dense = false,
  });

  final List<Combatant> combatants;
  final bool dense;

  final Attitude? value;
  final ValueChanged<Attitude?> onChanged;

  @override
  Widget build(BuildContext context) {
    int count(Attitude a) => combatants.where((c) => c.attitude == a).length;
    return Row(
      key: const Key('attitude-filter'),
      children: [
        Expanded(
          child: _FilterSegment(
            key: const Key('attitude-filter-all'),
            label: context.l5e.attitudeAll,
            count: combatants.length,
            selected: value == null,
            dense: dense,
            onPressed: () => onChanged(null),
          ),
        ),
        for (final a in Attitude.values) ...[
          SizedBox(width: dense ? 4 : 6),
          Expanded(
            child: _FilterSegment(
              key: Key('attitude-filter-${a.name}'),
              label: attitudePlural(context.l5e, a),
              count: count(a),
              attitude: a,
              selected: value == a,
              dense: dense,
              onPressed: count(a) == 0 && value != a
                  ? null
                  : () => onChanged(value == a ? null : a),
            ),
          ),
        ],
      ],
    );
  }
}

class _FilterSegment extends StatelessWidget {
  const _FilterSegment({
    super.key,
    required this.label,
    required this.count,
    required this.selected,
    required this.onPressed,
    this.attitude,
    this.dense = false,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback? onPressed;

  final Attitude? attitude;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final a = attitude;
    final color = a == null ? tokens.boneMuted : attitudeColor(context, a);
    final countColor = onPressed == null && !selected
        ? tokens.boneMuted
        : a == null
        ? tokens.bone
        : attitudeTextColor(context, a);
    return Semantics(
      selected: selected,
      button: true,
      label: context.l5e.attitudeFilterCount(label, count),
      excludeSemantics: true,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: Size(0, dense ? 36 : 48),
          padding: EdgeInsets.symmetric(horizontal: dense ? 2 : 4, vertical: dense ? 0 : 4),
          side: BorderSide(color: selected ? color : tokens.rune),
          backgroundColor: selected
              ? Color.alphaBlend(color.withValues(alpha: 0.18), tokens.stoneRaised)
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$count',
              style: theme.textTheme.labelLarge
                  ?.merge(AppTypography.numeric)
                  .copyWith(
                    color: countColor,
                    fontSize: dense ? 14 : 17,
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                  ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: selected ? tokens.bone : tokens.boneMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

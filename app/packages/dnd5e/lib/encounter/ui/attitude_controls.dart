import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/theme/typography.dart';
import 'package:opentrpg_core/core/ui/offline_widgets.dart';
import 'package:opentrpg_core/features/session/ui/session_feedback.dart';

import '../encounter_controller.dart';
import '../encounter_models.dart';
import 'combatant_avatar.dart';

/// Aliado · Neutral · Enemigo: three buttons, the chosen one filled with its
/// colour. The characters of the players are always allies, so for them the
/// buttons stay disabled and say why.
class AttitudeSelector extends ConsumerWidget {
  const AttitudeSelector({super.key, required this.campaignId, required this.combatant});

  final String campaignId;
  final Combatant combatant;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = combatant;
    final selector = OfflineAware(
      builder: (context, canWrite) => Row(
        key: Key('attitude-selector-${c.id}'),
        children: [
          for (final (i, a) in Attitude.values.indexed) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: _AttitudeButton(
                key: Key('attitude-${a.name}-${c.id}'),
                attitude: a,
                selected: c.attitude == a,
                onPressed: canWrite && c.attitudeEditable && c.attitude != a
                    ? () => runTableAction(
                        context,
                        () => ref.read(encounterControllerProvider(campaignId).notifier).setAttitude(c.id, a),
                      )
                    : null,
              ),
            ),
          ],
        ],
      ),
    );
    if (c.attitudeEditable) return selector;
    return Tooltip(message: 'Los personajes de los jugadores siempre son aliados', child: selector);
  }
}

class _AttitudeButton extends StatelessWidget {
  const _AttitudeButton({super.key, required this.attitude, required this.selected, required this.onPressed});

  final Attitude attitude;
  final bool selected;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final color = attitudeColor(context, attitude);
    final text = attitudeTextColor(context, attitude);
    final style = OutlinedButton.styleFrom(
      minimumSize: const Size(0, 40),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      side: BorderSide(color: selected ? color : tokens.rune),
      backgroundColor: selected ? Color.alphaBlend(color.withValues(alpha: 0.22), tokens.stoneRaised) : null,
      foregroundColor: selected ? tokens.bone : text,
      disabledForegroundColor: selected ? tokens.bone : tokens.boneMuted,
    );
    return Semantics(
      selected: selected,
      button: true,
      child: OutlinedButton(
        style: style,
        // The chosen one reads as chosen even when it cannot be pressed.
        onPressed: onPressed,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(attitude.label, maxLines: 1, style: const TextStyle(fontWeight: FontWeight.w600)),
        ),
      ),
    );
  }
}

/// Which attitudes the initiative shows: Todos, Aliados, Neutrales,
/// Enemigos. Four segments of the same width in one row, each with its count
/// over the word; an attitude nobody has stays visible but off.
class AttitudeFilter extends StatelessWidget {
  const AttitudeFilter({super.key, required this.combatants, required this.value, required this.onChanged});

  final List<Combatant> combatants;

  /// The attitude shown, or null for all.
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
            label: 'Todos',
            count: combatants.length,
            selected: value == null,
            onPressed: () => onChanged(null),
          ),
        ),
        for (final a in Attitude.values) ...[
          const SizedBox(width: 6),
          Expanded(
            child: _FilterSegment(
              key: Key('attitude-filter-${a.name}'),
              label: a.plural,
              count: count(a),
              attitude: a,
              selected: value == a,
              onPressed: count(a) == 0 && value != a ? null : () => onChanged(value == a ? null : a),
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
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback? onPressed;

  /// Null for "Todos".
  final Attitude? attitude;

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
      label: '$label: $count',
      excludeSemantics: true,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          side: BorderSide(color: selected ? color : tokens.rune),
          backgroundColor: selected ? Color.alphaBlend(color.withValues(alpha: 0.18), tokens.stoneRaised) : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$count',
              style: theme.textTheme.labelLarge
                  ?.merge(AppTypography.numeric)
                  .copyWith(color: countColor, fontSize: 17, fontWeight: FontWeight.w700, height: 1.1),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: theme.textTheme.labelSmall?.copyWith(color: selected ? tokens.bone : tokens.boneMuted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

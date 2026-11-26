import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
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

/// Which attitudes the initiative shows: all of them, or one.
class AttitudeFilter extends StatelessWidget {
  const AttitudeFilter({super.key, required this.combatants, required this.value, required this.onChanged});

  final List<Combatant> combatants;

  /// The attitude shown, or null for all.
  final Attitude? value;
  final ValueChanged<Attitude?> onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    int count(Attitude a) => combatants.where((c) => c.attitude == a).length;
    Widget chip({required Key key, required String label, required bool selected, required VoidCallback onTap, Color? dot}) =>
        ChoiceChip(
          key: key,
          selected: selected,
          onSelected: (_) => onTap(),
          showCheckmark: false,
          visualDensity: VisualDensity.compact,
          avatar: dot == null
              ? null
              : Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: dot)),
          label: Text(label),
          side: BorderSide(color: selected ? (dot ?? tokens.boneMuted) : tokens.rune),
        );
    return Wrap(
      key: const Key('attitude-filter'),
      spacing: 6,
      runSpacing: 6,
      children: [
        chip(
          key: const Key('attitude-filter-all'),
          label: 'Todos · ${combatants.length}',
          selected: value == null,
          onTap: () => onChanged(null),
        ),
        for (final a in Attitude.values)
          if (count(a) > 0 || value == a)
            chip(
              key: Key('attitude-filter-${a.name}'),
              label: '${a.plural} · ${count(a)}',
              selected: value == a,
              dot: attitudeColor(context, a),
              onTap: () => onChanged(value == a ? null : a),
            ),
      ],
    );
  }
}

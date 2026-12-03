import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/ui/offline_widgets.dart';
import 'package:opentrpg_core/features/session/ui/session_feedback.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../encounter_controller.dart';
import '../encounter_models.dart';
import 'combatant_avatar.dart';
import 'combatant_labels.dart';

export 'attitude_filter.dart';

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
                        () => ref
                            .read(encounterControllerProvider(campaignId).notifier)
                            .setAttitude(c.id, a),
                      )
                    : null,
              ),
            ),
          ],
        ],
      ),
    );
    if (c.attitudeEditable) return selector;
    return Tooltip(message: context.l5e.attitudeLocked, child: selector);
  }
}

class _AttitudeButton extends StatelessWidget {
  const _AttitudeButton({
    super.key,
    required this.attitude,
    required this.selected,
    required this.onPressed,
  });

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
      backgroundColor: selected
          ? Color.alphaBlend(color.withValues(alpha: 0.22), tokens.stoneRaised)
          : null,
      foregroundColor: selected ? tokens.bone : text,
      disabledForegroundColor: selected ? tokens.bone : tokens.boneMuted,
    );
    return Semantics(
      selected: selected,
      button: true,
      child: OutlinedButton(
        style: style,
        onPressed: onPressed,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            attitudeLabel(context.l5e, attitude),
            maxLines: 1,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}

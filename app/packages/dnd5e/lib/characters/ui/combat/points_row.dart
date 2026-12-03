import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/ui/app_message.dart';

import 'combat_support.dart';

class PointsRow extends StatelessWidget {
  const PointsRow({
    super.key,
    required this.id,
    required this.label,
    required this.removeTooltip,
    required this.giveTooltip,
    required this.points,
    required this.max,
    required this.canGive,
    required this.canSpend,
    required this.spendLabel,
    required this.spentMessage,
    required this.onChanged,
    this.color,
  });

  final String id;
  final String label;
  final String removeTooltip;
  final String giveTooltip;
  final int points;
  final int max;
  final bool canGive;
  final bool canSpend;
  final String spendLabel;
  final String spentMessage;
  final ValueChanged<int> onChanged;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: theme.textTheme.bodyLarge)),
          if (canSpend && points > 0)
            TextButton(
              key: Key('$id-spend'),
              onPressed: () {
                onChanged(points - 1);
                showAppMessage(context, spentMessage, key: Key('$id-spent'));
              },
              child: Text(spendLabel),
            ),
          if (canGive)
            IconButton(
              key: Key('$id-minus'),
              tooltip: removeTooltip,
              visualDensity: VisualDensity.compact,
              onPressed: points > 0 ? () => onChanged(points - 1) : null,
              icon: const Icon(Icons.remove),
            ),
          SizedBox(
            width: 32,
            child: max <= 1
                ? Icon(
                    points > 0 ? Icons.circle : Icons.circle_outlined,
                    key: Key('$id-value'),
                    size: 16,
                    color: color ?? theme.colorScheme.outline,
                  )
                : Text(
                    '$points',
                    key: Key('$id-value'),
                    textAlign: TextAlign.center,
                    style: numericStyle(theme.textTheme.titleMedium)?.copyWith(color: color),
                  ),
          ),
          if (canGive)
            IconButton(
              key: Key('$id-plus'),
              tooltip: giveTooltip,
              visualDensity: VisualDensity.compact,
              onPressed: points < max ? () => onChanged(points + 1) : null,
              icon: const Icon(Icons.add),
            ),
        ],
      ),
    );
  }
}

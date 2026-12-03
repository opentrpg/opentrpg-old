import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/ui/breakdown.dart';
import 'package:opentrpg_core/core/ui/stat_value.dart';

import '../../models.dart';
import 'combat_support.dart';

class CombatStatRow extends StatelessWidget {
  const CombatStatRow({
    super.key,
    required this.statKey,
    required this.label,
    required this.value,
    this.breakdown,
    this.trailing,
  });

  final String statKey;
  final String label;
  final String value;
  final ValueBreakdown? breakdown;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = numericStyle(theme.textTheme.titleMedium);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label, style: theme.textTheme.bodyLarge)),
          ?trailing,
          StatValue(
            statKey: statKey,
            title: label,
            text: value,
            breakdown: breakdown,
            style: style,
          ),
        ],
      ),
    );
  }
}

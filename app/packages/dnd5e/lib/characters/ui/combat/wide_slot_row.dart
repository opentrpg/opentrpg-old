import 'package:material_ui/material_ui.dart';

import 'combat_support.dart';

class WideSlotRow extends StatelessWidget {
  const WideSlotRow({
    super.key,
    required this.label,
    required this.count,
    required this.countKey,
    required this.pips,
    this.subtitle,
    this.info,
  });

  final String label;
  final String count;
  final Key countKey;
  final Widget pips;
  final String? subtitle;
  final Widget? info;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final titleStyle = theme.textTheme.titleMedium?.copyWith(
      fontFamily: theme.textTheme.bodyLarge?.fontFamily,
      fontWeight: FontWeight.w700,
      letterSpacing: 0,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 84),
                child: Text(label, style: titleStyle),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Align(alignment: AlignmentDirectional.centerStart, child: pips),
              ),
              const SizedBox(width: 12),
              Text(
                count,
                key: countKey,
                style: numericStyle(theme.textTheme.headlineSmall)
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              ?info,
            ],
          ),
          if (subtitle != null)
            Text(
              subtitle!,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
        ],
      ),
    );
  }
}

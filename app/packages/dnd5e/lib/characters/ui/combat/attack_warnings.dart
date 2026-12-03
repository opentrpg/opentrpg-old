import 'package:material_ui/material_ui.dart';

class AttackWarnings extends StatelessWidget {
  const AttackWarnings({super.key, required this.index, required this.warnings});

  final int index;
  final List<String> warnings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final small = theme.textTheme.bodySmall;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var w = 0; w < warnings.length; w++)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Row(
              key: Key('attack-warning-$index-$w'),
              children: [
                Icon(Icons.warning_amber, size: 16, color: theme.colorScheme.error),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(warnings[w], style: small?.copyWith(color: theme.colorScheme.error)),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

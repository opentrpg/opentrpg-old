import 'package:material_ui/material_ui.dart';

import 'pip.dart';

class PipRow extends StatelessWidget {
  const PipRow({
    super.key,
    required this.total,
    required this.filled,
    this.onTap,
    this.onLongPress,
    this.onSecondaryTap,
    this.semanticLabel,
    this.animated = true,
  });

  final int total;
  final int filled;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  final VoidCallback? onSecondaryTap;
  final String? semanticLabel;

  final bool animated;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Semantics(
      label: semanticLabel,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        onLongPress: onLongPress,
        onSecondaryTap: onSecondaryTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < total; i++)
                  Pip(filled: i < filled, color: color, animated: animated),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

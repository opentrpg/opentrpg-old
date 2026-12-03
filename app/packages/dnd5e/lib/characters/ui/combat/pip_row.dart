import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/use_markers.dart';

class PipRow extends StatelessWidget {
  const PipRow({
    super.key,
    required this.total,
    required this.filled,
    this.color,
    this.onTap,
    this.onLongPress,
    this.onSecondaryTap,
    this.semanticLabel,
  });

  final int total;
  final int filled;
  final Color? color;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  final VoidCallback? onSecondaryTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        onLongPress: onLongPress,
        onSecondaryTap: onSecondaryTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Center(
              widthFactor: 1,
              child: UseMarkers(total: total, spent: total - filled, color: color),
            ),
          ),
        ),
      ),
    );
  }
}

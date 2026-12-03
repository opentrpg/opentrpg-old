import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';

enum DockSide { left, right }

class DockDivider extends StatelessWidget {
  const DockDivider({super.key, required this.vertical, required this.onDrag});

  final bool vertical;
  final ValueChanged<double> onDrag;

  static const thickness = 8.0;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final line = Container(
      width: vertical ? 1 : null,
      height: vertical ? null : 1,
      color: tokens.rune,
    );
    return MouseRegion(
      cursor: vertical ? SystemMouseCursors.resizeColumn : SystemMouseCursors.resizeRow,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragUpdate: vertical ? (d) => onDrag(d.delta.dx) : null,
        onVerticalDragUpdate: vertical ? null : (d) => onDrag(d.delta.dy),
        child: SizedBox(
          width: vertical ? thickness : null,
          height: vertical ? null : thickness,
          child: Center(child: line),
        ),
      ),
    );
  }
}

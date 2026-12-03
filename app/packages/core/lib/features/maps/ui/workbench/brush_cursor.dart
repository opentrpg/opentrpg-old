import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/tokens.dart';
import 'fog_brush.dart';

class BrushCursor extends StatelessWidget {
  const BrushCursor({super.key, required this.hover, required this.brush, required this.tool});

  final Offset hover;
  final FogBrush brush;
  final MapTool tool;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Positioned(
      left: hover.dx - brush.size / 2,
      top: hover.dy - brush.size / 2,
      width: brush.size,
      height: brush.size,
      child: IgnorePointer(
        child: DecoratedBox(
          key: const Key('brush-cursor'),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: tool == MapTool.reveal ? tokens.bone : tokens.boneMuted,
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}

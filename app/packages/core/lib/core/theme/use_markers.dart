import 'package:material_ui/material_ui.dart';

import 'app_style.dart';
import 'tokens.dart';

class UseMarkers extends StatelessWidget {
  const UseMarkers({
    super.key,
    required this.total,
    required this.spent,
    this.color,
    this.onMarkerTap,
    this.semanticsLabel,
    this.size = 16,
    this.gap = 6,
  });

  final int total;
  final int spent;

  final Color? color;

  final ValueChanged<int>? onMarkerTap;
  final String? semanticsLabel;
  final double size;
  final double gap;

  int get available => (total - spent).clamp(0, total);

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final shape = context.styleTokens.useMarker;
    final tone = color ?? tokens.bone;
    final tap = onMarkerTap;
    return Semantics(
      label: semanticsLabel,
      value: '$available/$total',
      child: Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (var i = 0; i < total; i++)
            _marker(
              UseMarkerPainter(
                shape: shape,
                spent: i >= available,
                color: tone,
                cross: tokens.boneMuted,
              ),
              tap == null ? null : () => tap(i),
            ),
        ],
      ),
    );
  }

  Widget _marker(UseMarkerPainter painter, VoidCallback? onTap) {
    final box = CustomPaint(size: Size.square(size), painter: painter);
    if (onTap == null) return box;
    return GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: box);
  }
}

class UseMarkerPainter extends CustomPainter {
  const UseMarkerPainter({
    required this.shape,
    required this.spent,
    required this.color,
    required this.cross,
  });

  final UseMarkerShape shape;
  final bool spent;
  final Color color;
  final Color cross;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    switch (shape) {
      case UseMarkerShape.crossedBox:
        final line = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = color;
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect.deflate(0.5), const Radius.circular(1)),
          line,
        );
        if (!spent) return;
        final mark = Paint()
          ..strokeWidth = 1.6
          ..color = cross;
        final inner = rect.deflate(size.width * 0.19);
        canvas
          ..drawLine(inner.topLeft, inner.bottomRight, mark)
          ..drawLine(inner.bottomLeft, inner.topRight, mark);
      case UseMarkerShape.dot:
        final paint = Paint()
          ..color = color
          ..strokeWidth = 2
          ..style = spent ? PaintingStyle.stroke : PaintingStyle.fill;
        canvas.drawCircle(rect.center, size.shortestSide / 2 - 1, paint);
    }
  }

  @override
  bool shouldRepaint(UseMarkerPainter old) =>
      old.shape != shape || old.spent != spent || old.color != color || old.cross != cross;
}

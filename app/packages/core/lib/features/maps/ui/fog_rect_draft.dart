import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/tokens.dart';

class FogRectDraft extends StatelessWidget {
  const FogRectDraft({super.key, required this.rect});

  final Rect rect;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: CustomPaint(
      key: const Key('fog-rect-draft'),
      size: Size.infinite,
      painter: _DraftPainter(rect, context.tokens.ember),
    ),
  );
}

class _DraftPainter extends CustomPainter {
  _DraftPainter(this.rect, this.color);

  final Rect rect;
  final Color color;

  static const _dash = 8.0;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Rect.fromLTRB(
      rect.left * size.width,
      rect.top * size.height,
      rect.right * size.width,
      rect.bottom * size.height,
    );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final corners = [box.topLeft, box.topRight, box.bottomRight, box.bottomLeft, box.topLeft];
    for (var i = 0; i < 4; i++) {
      final from = corners[i];
      final edge = corners[i + 1] - from;
      final length = edge.distance;
      if (length == 0) continue;
      final unit = edge / length;
      for (var t = 0.0; t < length; t += _dash * 2) {
        canvas.drawLine(from + unit * t, from + unit * math.min(t + _dash, length), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DraftPainter old) => old.rect != rect || old.color != color;
}

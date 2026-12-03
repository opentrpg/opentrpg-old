import 'package:flutter/widgets.dart';

class PanelCornerPainter extends CustomPainter {
  const PanelCornerPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    for (final inset in [5.0, 10.0]) {
      canvas.drawLine(
        Offset(size.width - 4, size.height - 4 - inset),
        Offset(size.width - 4 - inset, size.height - 4),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(PanelCornerPainter old) => old.color != color;
}

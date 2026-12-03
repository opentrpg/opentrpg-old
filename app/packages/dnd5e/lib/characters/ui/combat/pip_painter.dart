import 'package:material_ui/material_ui.dart';

class PipPainter extends CustomPainter {
  PipPainter({required this.filled, required this.color, required this.stroke})
    : super(repaint: stroke);

  final bool filled;
  final Color color;
  final Animation<double> stroke;

  bool get spending => !filled && stroke.value < 1;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final side = size.shortestSide - 4;
    final box = Rect.fromCenter(center: size.center(Offset.zero), width: side, height: side);
    canvas.drawRRect(
      RRect.fromRectAndRadius(box, const Radius.circular(3)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = filled ? color : color.withValues(alpha: 0.7),
    );
    if (filled) return;
    final reach = Curves.easeOut.transform(stroke.value.clamp(0.0, 1.0));
    final cross = Paint()
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..color = color.withValues(alpha: 0.7);
    final inner = box.deflate(side * 0.22);
    final first = (reach * 2).clamp(0.0, 1.0);
    final second = (reach * 2 - 1).clamp(0.0, 1.0);
    canvas.drawLine(inner.topLeft, Offset.lerp(inner.topLeft, inner.bottomRight, first)!, cross);
    if (second > 0) {
      canvas.drawLine(
        inner.topRight,
        Offset.lerp(inner.topRight, inner.bottomLeft, second)!,
        cross,
      );
    }
  }

  @override
  bool shouldRepaint(PipPainter old) =>
      old.filled != filled || old.color != color || old.stroke != stroke;
}

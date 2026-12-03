import 'package:material_ui/material_ui.dart';

class PipPainter extends CustomPainter {
  PipPainter({required this.filled, required this.color, required this.stroke, required this.rim})
    : super(repaint: stroke);

  final bool filled;
  final Color color;
  final Animation<double> stroke;

  final Color rim;

  bool get spending => !filled && stroke.value < 1;

  Path _diamond(Offset c, double r) => Path()
    ..moveTo(c.dx, c.dy - r)
    ..lineTo(c.dx + r, c.dy)
    ..lineTo(c.dx, c.dy + r)
    ..lineTo(c.dx - r, c.dy)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 1.5;
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.miter
      ..color = color;
    canvas.drawPath(_diamond(c, r), outline);
    final t = stroke.value;
    final light = filled ? 1.0 : (t < 1 ? 1 - t : 0.0);
    if (light > 0) {
      canvas.drawPath(_diamond(c, r - 4), Paint()..color = color.withValues(alpha: light));
      canvas.drawPath(
        _diamond(c, r - 4),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = rim.withValues(alpha: 0.5 * light),
      );
    }
    if (spending) {
      final from = c + Offset(-r * 0.75, -r * 0.75);
      final to = c + Offset(r * 0.75, r * 0.75);
      final reach = Curves.easeOut.transform((t / 0.7).clamp(0.0, 1.0));
      final alpha = t < 0.7 ? 1.0 : (1 - t) / 0.3;
      canvas.drawLine(
        from,
        Offset.lerp(from, to, reach)!,
        Paint()
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round
          ..color = color.withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(PipPainter old) =>
      old.filled != filled || old.color != color || old.stroke != stroke || old.rim != rim;
}

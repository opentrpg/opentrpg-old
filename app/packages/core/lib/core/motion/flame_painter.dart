import 'dart:math' as math;

import 'package:flutter/widgets.dart';

class FlamePainter extends CustomPainter {
  FlamePainter({
    required this.ignite,
    required this.ember,
    required this.color,
    required this.core,
    this.inset = 0,
  }) : super(repaint: Listenable.merge([ignite, ember]));

  final Animation<double> ignite;
  final Animation<double> ember;
  final Color color;
  final Color core;
  final double inset;

  static const _spacing = 11.0;

  @override
  void paint(Canvas canvas, Size size) {
    final progress = Curves.easeOut.transform(ignite.value.clamp(0.0, 1.0));
    if (progress == 0 || size.isEmpty) return;
    final rect = (Offset.zero & size).deflate(inset + 1);
    if (rect.isEmpty) return;
    final top = rect.bottom - rect.height * progress;
    final phase = ember.value;

    canvas.save();
    canvas.clipRect(Rect.fromLTRB(rect.left - 2, top - 14, rect.right + 2, rect.bottom + 2));

    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..color = color.withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = color.withValues(alpha: 0.9);
    canvas.drawRect(rect, glow);
    canvas.drawRect(rect, edge);

    final outer = Paint()..color = color.withValues(alpha: 0.75);
    final inner = Paint()..color = core.withValues(alpha: 0.85);

    var i = 0;
    for (var y = rect.bottom; y > top; y -= _spacing, i++) {
      final fade = ((y - top) / (rect.height * 0.25 + 1)).clamp(0.0, 1.0);
      for (final side in const [-1.0, 1.0]) {
        final x = side < 0 ? rect.left : rect.right;
        final height = _height(phase, i, side) * (0.4 + 0.6 * fade);
        _tongue(canvas, Offset(x, y), height, -side, outer, inner);
      }
    }
    var j = 0;
    for (var x = rect.left + _spacing; x < rect.right - _spacing / 2; x += _spacing, j++) {
      final height = _height(phase, j + 31, 0) * 0.8;
      _tongue(canvas, Offset(x, rect.bottom), height, 0, outer, inner);
    }
    canvas.restore();
  }

  double _height(double phase, int i, double side) {
    final wave = math.sin(2 * math.pi * (phase + i * 0.23 + side * 0.31));
    return 9 + 3 * wave;
  }

  void _tongue(Canvas canvas, Offset base, double height, double lean, Paint outer, Paint inner) {
    Path shape(double h, double w) {
      final tip = base + Offset(lean * w * 0.8, -h);
      return Path()
        ..moveTo(base.dx - w, base.dy)
        ..lineTo(base.dx - w * 0.5 + lean * w * 0.3, base.dy - h * 0.55)
        ..lineTo(tip.dx, tip.dy)
        ..lineTo(base.dx + w * 0.5 + lean * w * 0.3, base.dy - h * 0.55)
        ..lineTo(base.dx + w, base.dy)
        ..close();
    }

    canvas.drawPath(shape(height, 4), outer);
    canvas.drawPath(shape(height * 0.55, 2), inner);
  }

  @override
  bool shouldRepaint(FlamePainter old) =>
      old.ignite != ignite ||
      old.ember != ember ||
      old.color != color ||
      old.core != core ||
      old.inset != inset;
}

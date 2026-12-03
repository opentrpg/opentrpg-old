import 'dart:math' as math;

import 'package:flutter/widgets.dart';

class RisingRunesPainter extends CustomPainter {
  RisingRunesPainter({required this.progress, required this.color}) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;

  static const _glyphs = <List<(Offset, Offset)>>[
    [
      (Offset(0.5, 0), Offset(0.5, 1)),
      (Offset(0.5, 0.45), Offset(0.15, 0.1)),
      (Offset(0.5, 0.45), Offset(0.85, 0.1)),
    ],
    [
      (Offset(0.3, 0), Offset(0.3, 1)),
      (Offset(0.3, 0.2), Offset(0.75, 0.5)),
      (Offset(0.75, 0.5), Offset(0.3, 0.8)),
    ],
    [
      (Offset(0.2, 0), Offset(0.2, 1)),
      (Offset(0.8, 0), Offset(0.8, 1)),
      (Offset(0.2, 0.3), Offset(0.8, 0.7)),
    ],
    [
      (Offset(0.5, 0), Offset(0.15, 0.5)),
      (Offset(0.15, 0.5), Offset(0.5, 1)),
      (Offset(0.5, 1), Offset(0.85, 0.5)),
      (Offset(0.85, 0.5), Offset(0.5, 0)),
    ],
    [
      (Offset(0.3, 0), Offset(0.3, 1)),
      (Offset(0.3, 0), Offset(0.8, 0.3)),
      (Offset(0.3, 0.35), Offset(0.8, 0.65)),
    ],
  ];

  static final _runes = List.generate(16, (i) {
    final random = math.Random(300 + i);
    return (
      x: random.nextDouble(),
      glyph: random.nextInt(_glyphs.length),
      size: 14 + random.nextDouble() * 16,
      speed: 0.6 + random.nextDouble() * 0.5,
      delay: random.nextDouble() * 0.35,
    );
  });

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    if (t <= 0 || t >= 1 || size.isEmpty) return;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2;
    for (final rune in _runes) {
      final local = ((t - rune.delay) / (1 - rune.delay)).clamp(0.0, 1.0);
      if (local == 0 || local == 1) continue;
      final y = size.height + rune.size - local * (size.height + rune.size * 2) * rune.speed;
      final origin = Offset(rune.x * (size.width - rune.size), y);
      paint.color = color.withValues(alpha: math.sin(math.pi * local) * 0.9);
      for (final (from, to) in _glyphs[rune.glyph]) {
        canvas.drawLine(origin + from * rune.size, origin + to * rune.size, paint);
      }
    }
  }

  @override
  bool shouldRepaint(RisingRunesPainter old) => old.progress != progress || old.color != color;
}

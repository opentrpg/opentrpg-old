import 'package:material_ui/material_ui.dart';

import 'die_painter.dart';
import 'throw_simulation.dart';

class ThrowPainter extends CustomPainter {
  ThrowPainter({
    required this.dice,
    required this.frames,
    required this.radius,
    required this.opacity,
    required this.painter,
  });

  final List<TrayDie> dice;
  final List<ThrowFrame> frames;
  final double radius;
  final double opacity;
  final DiePainter painter;

  @override
  void paint(Canvas canvas, Size size) {
    final units = dice.any((d) => d.tens);
    final order = [for (var i = 0; i < dice.length; i++) i]
      ..sort((a, b) => frames[a].height.compareTo(frames[b].height));
    for (final i in order) {
      painter.paintShadow(canvas, frames[i].position, radius, frames[i].height, opacity);
    }
    for (final i in order) {
      final frame = frames[i];
      final scale = 1 + frame.height * 0.22;
      painter.paint(
        canvas,
        dice[i],
        frame.position - Offset(0, frame.height * radius * 0.35),
        radius * scale,
        frame.rotation,
        opacity: opacity,
        units: units && dice[i].sides == 10,
      );
    }
  }

  @override
  bool shouldRepaint(ThrowPainter old) => true;
}

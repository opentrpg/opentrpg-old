import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'app_style.dart';
import 'tokens.dart';

class HpMeter extends StatelessWidget {
  const HpMeter({
    super.key,
    required this.current,
    required this.max,
    this.color,
    this.semanticsLabel,
  });

  final int current;
  final int max;

  final Color? color;
  final String? semanticsLabel;

  static int boxesFor(int max) => math.max(1, math.min(max, StyleTokens.hpBoxes));

  static int filledBoxes(int current, int max) {
    final boxes = boxesFor(max);
    if (max <= 0 || current <= 0) return 0;
    if (current >= max) return boxes;
    return (current * boxes / max).round().clamp(1, boxes - 1);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final display = context.styleTokens.hpDisplay;
    final painter = HpMeterPainter(
      display: display,
      boxes: boxesFor(max),
      filled: filledBoxes(current, max),
      fraction: max <= 0 ? 0 : (current / max).clamp(0.0, 1.0),
      color: color ?? tokens.moss,
      track: tokens.rune,
    );
    return Semantics(
      label: semanticsLabel,
      value: '$current/$max',
      child: SizedBox(
        height: display == HpDisplay.boxes ? 10 : 8,
        width: double.infinity,
        child: CustomPaint(painter: painter),
      ),
    );
  }
}

class HpMeterPainter extends CustomPainter {
  const HpMeterPainter({
    required this.display,
    required this.boxes,
    required this.filled,
    required this.fraction,
    required this.color,
    required this.track,
  });

  final HpDisplay display;
  final int boxes;
  final int filled;
  final double fraction;
  final Color color;
  final Color track;

  static const boxGap = 2.4;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    switch (display) {
      case HpDisplay.boxes:
        final width = (size.width - boxGap * (boxes - 1)) / boxes;
        final fill = Paint()..color = color;
        final line = Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1;
        for (var i = 0; i < boxes; i++) {
          final rect = Rect.fromLTWH(i * (width + boxGap), 0, width, size.height).deflate(0.5);
          final box = RRect.fromRectAndRadius(rect, const Radius.circular(1));
          canvas.drawRRect(box, i < filled ? fill : line);
        }
      case HpDisplay.bar:
        final radius = Radius.circular(size.height / 2);
        canvas.drawRRect(
          RRect.fromRectAndRadius(Offset.zero & size, radius),
          Paint()..color = track,
        );
        if (fraction <= 0) return;
        final bar = Rect.fromLTWH(0, 0, size.width * fraction, size.height);
        canvas.drawRRect(RRect.fromRectAndRadius(bar, radius), Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(HpMeterPainter old) =>
      old.display != display ||
      old.boxes != boxes ||
      old.filled != filled ||
      old.fraction != fraction ||
      old.color != color ||
      old.track != track;
}

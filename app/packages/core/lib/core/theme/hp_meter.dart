import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'app_style.dart';
import 'tokens.dart';

class HpMeter extends StatelessWidget {
  const HpMeter({
    super.key,
    required this.current,
    required this.max,
    this.temporary = 0,
    this.height,
    this.color,
    this.semanticsLabel,
  });

  final int current;
  final int max;
  final int temporary;
  final double? height;

  final Color? color;
  final String? semanticsLabel;

  static int boxesFor(int max) => math.max(1, math.min(max, StyleTokens.hpBoxes));

  static int filledBoxes(int current, int max) {
    final boxes = boxesFor(max);
    if (max <= 0 || current <= 0) return 0;
    if (current >= max) return boxes;
    return (current * boxes / max).round().clamp(1, boxes - 1);
  }

  static int temporaryBoxes(int current, int temporary, int max) {
    if (max <= 0 || temporary <= 0) return 0;
    final boxes = boxesFor(max);
    final room = boxes - filledBoxes(current, max);
    return (temporary * boxes / max).ceil().clamp(0, room);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final display = context.styleTokens.hpDisplay;
    final extra = temporary < 0 ? 0 : temporary;
    final scale = max <= 0 ? 0 : max + extra;
    final painter = HpMeterPainter(
      display: display,
      boxes: boxesFor(max),
      filled: filledBoxes(current, max),
      fraction: scale <= 0 ? 0 : (current / scale).clamp(0.0, 1.0),
      color: color ?? tokens.moss,
      track: tokens.rune,
      temporaryBoxes: temporaryBoxes(current, extra, max),
      temporaryFraction: scale <= 0 ? 0 : (extra / scale).clamp(0.0, 1.0),
      temporaryColor: tokens.arcane,
    );
    return Semantics(
      label: semanticsLabel,
      value: '$current/$max',
      child: SizedBox(
        height: height ?? (display == HpDisplay.boxes ? 10 : 8),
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
    this.temporaryBoxes = 0,
    this.temporaryFraction = 0,
    this.temporaryColor,
  });

  final HpDisplay display;
  final int boxes;
  final int filled;
  final double fraction;
  final Color color;
  final Color track;
  final int temporaryBoxes;
  final double temporaryFraction;
  final Color? temporaryColor;

  static const boxGap = 2.4;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    switch (display) {
      case HpDisplay.boxes:
        final width = (size.width - boxGap * (boxes - 1)) / boxes;
        final fill = Paint()..color = color;
        final extra = Paint()..color = temporaryColor ?? color;
        final line = Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1;
        for (var i = 0; i < boxes; i++) {
          final rect = Rect.fromLTWH(i * (width + boxGap), 0, width, size.height).deflate(0.5);
          final box = RRect.fromRectAndRadius(rect, const Radius.circular(1));
          final paint = i < filled
              ? fill
              : i < filled + temporaryBoxes
              ? extra
              : line;
          canvas.drawRRect(box, paint);
        }
      case HpDisplay.bar:
        final radius = Radius.circular(size.height / 2);
        canvas.drawRRect(
          RRect.fromRectAndRadius(Offset.zero & size, radius),
          Paint()..color = track,
        );
        final end = size.width * (fraction + temporaryFraction);
        if (temporaryFraction > 0) {
          final extra = Rect.fromLTWH(0, 0, end, size.height);
          canvas.drawRRect(
            RRect.fromRectAndRadius(extra, radius),
            Paint()..color = temporaryColor ?? color,
          );
        }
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
      old.track != track ||
      old.temporaryBoxes != temporaryBoxes ||
      old.temporaryFraction != temporaryFraction ||
      old.temporaryColor != temporaryColor;
}

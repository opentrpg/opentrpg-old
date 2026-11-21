import 'dart:math' as math;
import 'dart:ui' show PointMode;

import 'package:flutter/widgets.dart';

import '../theme/tokens.dart';
import 'motion_settings.dart';

/// A burst of glitter ([AppTokens.oldGold]) over [child], the flash of a
/// natural 20: flakes fly out from the centre and fade in [duration], once,
/// when it is first built. Under reduced motion ([MotionScope]) nothing
/// moves: the flakes show still around the centre.
class GlitterBurst extends StatefulWidget {
  const GlitterBurst({super.key, required this.child, this.seed = 20});

  /// Length of the burst (under 600 ms).
  static const duration = Duration(milliseconds: 520);

  final Widget child;

  /// Seed of the flakes.
  final int seed;

  @override
  State<GlitterBurst> createState() => GlitterBurstState();
}

class GlitterBurstState extends State<GlitterBurst> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: GlitterBurst.duration,
  );

  bool _started = false;

  /// Whether the flakes are drawn still (reduced motion).
  bool get still => _still;
  bool _still = false;

  /// Whether the burst is playing.
  bool get animating => _controller.isAnimating;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MotionScope.reducedOf(context)) {
      _still = true;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: GlitterBurstPainter(
                progress: _controller,
                color: context.tokens.oldGold,
                seed: widget.seed,
                still: _still,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Flakes of [color] that fly out from the centre and fade with [progress];
/// nothing at 0 and 1. [still] draws them at rest, half way out, whatever the
/// progress.
class GlitterBurstPainter extends CustomPainter {
  GlitterBurstPainter({
    required this.progress,
    required this.color,
    required this.seed,
    this.still = false,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;
  final int seed;
  final bool still;

  static const _flakes = 28;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final t = still ? 0.5 : progress.value;
    if (t <= 0 || t >= 1) return;
    final alpha = still ? 0.9 : (1 - Curves.easeIn.transform(t));
    final centre = size.center(Offset.zero);
    // The flakes travel inside the ellipse inscribed in the box, kept clear of
    // its edges by the size of the largest glint, so none is cut in half when
    // the burst is clipped to its box.
    const margin = 9.0;
    final reachX = math.max(0.0, size.width / 2 - margin);
    final reachY = math.max(0.0, size.height / 2 - margin);
    final travel = Curves.easeOutCubic.transform(t);
    final random = math.Random(seed);
    final paint = Paint()
      ..color = color.withValues(alpha: alpha)
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < _flakes; i++) {
      final angle = random.nextDouble() * math.pi * 2;
      final distance = (0.62 + random.nextDouble() * 0.38) * travel;
      final point = centre + Offset(math.cos(angle) * reachX, math.sin(angle) * reachY) * distance;
      final flake = 1.5 + random.nextDouble() * 2;
      if (i % 4 == 0) {
        // A four-pointed glint.
        paint.strokeWidth = 1.4;
        canvas
          ..drawLine(point - Offset(flake * 2, 0), point + Offset(flake * 2, 0), paint)
          ..drawLine(point - Offset(0, flake * 2), point + Offset(0, flake * 2), paint);
      } else {
        paint.strokeWidth = flake;
        canvas.drawPoints(PointMode.points, [point], paint);
      }
    }
  }

  @override
  bool shouldRepaint(GlitterBurstPainter old) =>
      old.progress != progress || old.color != color || old.seed != seed || old.still != still;
}

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'tokens.dart';

/// The signature of the "resin dice" identity: a polished resin fill made of
/// the set's main resin ([AppTokens.ember]) swirled with magic
/// ([AppTokens.arcane]) over the night, plus a few flakes of glitter
/// ([AppTokens.oldGold]).
///
/// Reserved for a handful of places: the HP bar, the dice button, the ring of
/// a character's portrait and the logo. Everything else is flat tokens.
class ResinPainter extends CustomPainter {
  ResinPainter({
    required this.tokens,
    this.shape = const RoundedRectangleBorder(),
    this.seed = 20,
    this.glitter = 1,
    this.depth = 1,
  });

  final AppTokens tokens;

  /// Outline the resin fills.
  final ShapeBorder shape;

  /// Seed of the swirl centre and of the glitter.
  final int seed;

  /// Glitter amount: 0 none, 1 the default sprinkle.
  final double glitter;

  /// How much of the night shows through: 1 is the full resin, lower values
  /// darken it (for a low or empty state).
  final double depth;

  static final _flakes = <int, Float32List>{};

  /// Glitter positions in a unit square, cached per seed.
  static Float32List _unitFlakes(int seed) => _flakes.putIfAbsent(seed, () {
    final random = math.Random(seed);
    const count = 48;
    final list = Float32List(count * 2);
    for (var i = 0; i < count; i++) {
      list[i * 2] = random.nextDouble();
      list[i * 2 + 1] = random.nextDouble();
    }
    return list;
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final path = shape.getOuterPath(rect);
    canvas.save();
    canvas.clipPath(path);

    final night = Color.lerp(tokens.obsidian, tokens.ember, 0.18)!;
    final resin = Color.lerp(night, tokens.ember, depth.clamp(0, 1))!;
    final swirl = Color.lerp(night, tokens.arcane, depth.clamp(0, 1) * 0.85)!;
    canvas.drawRect(rect, Paint()..color = night);

    // Off-centre sweep: the swirl of a poured die.
    final random = math.Random(seed);
    final centre = Offset(
      size.width * (0.3 + random.nextDouble() * 0.4),
      size.height * (0.25 + random.nextDouble() * 0.5),
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.sweep(
          centre,
          [resin, swirl, resin.withValues(alpha: 0.75), night, resin],
          const [0, 0.3, 0.55, 0.8, 1],
          TileMode.clamp,
          random.nextDouble() * math.pi * 2,
          random.nextDouble() * math.pi * 2 + math.pi * 2,
        ),
    );
    // Polish: a soft highlight from the top, the light of the table.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(rect.topCenter, rect.bottomCenter, [
          tokens.bone.withValues(alpha: 0.16),
          tokens.bone.withValues(alpha: 0),
        ]),
    );

    if (glitter > 0) {
      final unit = _unitFlakes(seed);
      final count =
          (unit.length / 2 * glitter.clamp(0, 1) * math.min(1, size.width * size.height / 4000))
              .round();
      final points = Float32List(count * 2);
      for (var i = 0; i < count; i++) {
        points[i * 2] = unit[i * 2] * size.width;
        points[i * 2 + 1] = unit[i * 2 + 1] * size.height;
      }
      canvas.drawRawPoints(
        ui.PointMode.points,
        points,
        Paint()
          ..color = tokens.oldGold.withValues(alpha: 0.85)
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(ResinPainter old) =>
      old.tokens != tokens ||
      old.shape != shape ||
      old.seed != seed ||
      old.glitter != glitter ||
      old.depth != depth;
}

/// A [child] on a resin fill of [shape], in the current set.
class ResinSurface extends StatelessWidget {
  const ResinSurface({
    super.key,
    this.child,
    this.shape = const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
    this.seed = 20,
    this.glitter = 1,
    this.depth = 1,
  });

  final Widget? child;
  final ShapeBorder shape;
  final int seed;
  final double glitter;
  final double depth;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: ResinPainter(
      tokens: context.tokens,
      shape: shape,
      seed: seed,
      glitter: glitter,
      depth: depth,
    ),
    child: child,
  );
}

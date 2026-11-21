import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'app_style.dart';
import 'tokens.dart';

/// Very subtle film grain: deterministic dots on a [tile]-sized square that is
/// repeated over the whole area. The dots of each (seed, density, tile) are
/// computed once and cached, so repaints only replay them.
class GrainPainter extends CustomPainter {
  GrainPainter({
    required this.color,
    this.opacity = 0.05,
    this.density = 0.012,
    this.seed = 7,
    this.tile = 128,
  });

  /// Colour of the dots (usually the text colour of the theme).
  final Color color;

  /// Alpha applied to [color].
  final double opacity;

  /// Dots per square pixel.
  final double density;
  final int seed;

  /// Side of the repeated square, in logical pixels.
  final double tile;

  static final _cache = <(int, double, double), Float32List>{};

  /// The cached dots of one tile, as x/y pairs.
  Float32List get points => _cache.putIfAbsent((seed, density, tile), () {
    final random = math.Random(seed);
    final count = (tile * tile * density).round();
    final list = Float32List(count * 2);
    for (var i = 0; i < count; i++) {
      list[i * 2] = random.nextDouble() * tile;
      list[i * 2 + 1] = random.nextDouble() * tile;
    }
    return list;
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final dots = points;
    final paint = Paint()
      ..color = color.withValues(alpha: opacity)
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    for (var y = 0.0; y < size.height; y += tile) {
      for (var x = 0.0; x < size.width; x += tile) {
        canvas.save();
        canvas.translate(x, y);
        canvas.drawRawPoints(ui.PointMode.points, dots, paint);
        canvas.restore();
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(GrainPainter old) =>
      old.color != color ||
      old.opacity != opacity ||
      old.density != density ||
      old.seed != seed ||
      old.tile != tile;
}

/// Fills its area with the page background ([AppTokens.obsidian] by default)
/// plus a [GrainPainter] behind [child]. The grain sits in its own layer so it
/// is not repainted with the content, and is left out when the textures are
/// off ([AppStyle.textures]).
class GrainBackground extends StatelessWidget {
  const GrainBackground({super.key, required this.child, this.color, this.opacity = 0.05});

  final Widget child;

  /// Background colour; defaults to the page background of the theme.
  final Color? color;

  /// Strength of the grain.
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    if (!context.appStyle.textures) {
      return ColoredBox(color: color ?? tokens.obsidian, child: child);
    }
    return ColoredBox(
      color: color ?? tokens.obsidian,
      child: CustomPaint(
        painter: GrainPainter(color: tokens.bone, opacity: opacity),
        isComplex: true,
        child: child,
      ),
    );
  }
}

/// Card of the "resin dice" identity: a tonal [AppTokens.stone] surface with
/// rounded corners and a hairline in [AppTokens.rune]. No gold and no wobble:
/// ornament is reserved for what carries meaning (a turn, what everyone sees).
/// [ParchmentCard] and [StoneCard] are styled variants of it.
class RuneCard extends StatelessWidget {
  const RuneCard({
    super.key,
    required this.child,
    this.margin,
    this.padding,
    this.onTap,
    this.color,
    this.borderColor,
  });

  final Widget child;

  /// Defaults to the card theme's margin.
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  /// Fill; defaults to [AppTokens.stone].
  final Color? color;

  /// Hairline; defaults to [AppTokens.rune].
  final Color? borderColor;

  static const corner = 12.0;

  static const _shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(corner)),
  );

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    Widget content = padding == null ? child : Padding(padding: padding!, child: child);
    if (onTap != null) content = InkWell(onTap: onTap, child: content);
    return Padding(
      padding: margin ?? theme.cardTheme.margin ?? const EdgeInsets.all(4),
      child: Material(
        color: color ?? tokens.stone,
        clipBehavior: Clip.antiAlias,
        shape: _shape.copyWith(
          side: BorderSide(color: (borderColor ?? tokens.rune).withValues(alpha: 0.8)),
        ),
        child: content,
      ),
    );
  }
}

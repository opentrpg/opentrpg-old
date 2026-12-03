import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'app_style.dart';
import 'stripe.dart';
import 'tokens.dart';

class GrainPainter extends CustomPainter {
  GrainPainter({
    required this.color,
    this.opacity = 0.05,
    this.density = 0.012,
    this.seed = 7,
    this.tile = 128,
  });

  final Color color;

  final double opacity;

  final double density;
  final int seed;

  final double tile;

  static final _cache = <(int, double, double), Float32List>{};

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

class GrainBackground extends StatelessWidget {
  const GrainBackground({super.key, required this.child, this.color, this.opacity = 0.05});

  final Widget child;

  final Color? color;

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

class RuneCard extends StatelessWidget {
  const RuneCard({
    super.key,
    required this.child,
    this.margin,
    this.padding,
    this.onTap,
    this.color,
    this.borderColor,
    this.stripe,
  });

  final Widget child;

  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  final Color? color;

  final Color? borderColor;

  final Color? stripe;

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
    if (stripe != null) {
      content = DecoratedBox(
        decoration: BoxDecoration(
          border: BorderDirectional(
            start: BorderSide(color: stripe!, width: stripeWidth),
          ),
        ),
        child: content,
      );
    }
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

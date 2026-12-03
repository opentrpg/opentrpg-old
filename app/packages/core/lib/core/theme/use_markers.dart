import 'package:material_ui/material_ui.dart';

import '../motion/motion_settings.dart';
import 'app_style.dart';
import 'tokens.dart';

class UseMarkers extends StatelessWidget {
  const UseMarkers({
    super.key,
    required this.total,
    required this.spent,
    this.color,
    this.onMarkerTap,
    this.semanticsLabel,
    this.size = 16,
    this.gap = 6,
    this.tally = false,
  });

  static const strokeDuration = Duration(milliseconds: 180);

  final int total;
  final int spent;

  final Color? color;
  final ValueChanged<int>? onMarkerTap;
  final String? semanticsLabel;
  final double size;
  final double gap;

  final bool tally;

  int get available => (total - spent).clamp(0, total);

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final shape = context.styleTokens.useMarker;
    final tone = color ?? tokens.bone;
    final tap = onMarkerTap;
    final marks = spent.clamp(0, total);
    return Semantics(
      label: semanticsLabel,
      value: tally ? '$marks/$total' : '$available/$total',
      child: Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (var i = 0; i < total; i++)
            _UseMarker(
              shape: shape,
              spent: tally ? i < marks : i >= available,
              tally: tally,
              color: tone,
              cross: tokens.boneMuted,
              size: size,
              onTap: tap == null ? null : () => tap(i),
            ),
        ],
      ),
    );
  }
}

class _UseMarker extends StatefulWidget {
  const _UseMarker({
    required this.shape,
    required this.spent,
    required this.tally,
    required this.color,
    required this.cross,
    required this.size,
    this.onTap,
  });

  final UseMarkerShape shape;
  final bool spent;
  final bool tally;
  final Color color;
  final Color cross;
  final double size;
  final VoidCallback? onTap;

  @override
  State<_UseMarker> createState() => _UseMarkerState();
}

class _UseMarkerState extends State<_UseMarker> with SingleTickerProviderStateMixin {
  late final AnimationController _stroke = AnimationController(
    vsync: this,
    duration: UseMarkers.strokeDuration,
    value: 1,
  );

  @override
  void didUpdateWidget(_UseMarker oldWidget) {
    super.didUpdateWidget(oldWidget);
    final reduced = MotionScope.reducedOf(context);
    if (!oldWidget.spent && widget.spent && !reduced) {
      _stroke.forward(from: 0);
    } else if (_stroke.value != 1 && (!widget.spent || reduced)) {
      _stroke.value = 1;
    }
  }

  @override
  void dispose() {
    _stroke.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final painter = UseMarkerPainter(
      shape: widget.shape,
      spent: widget.spent,
      tally: widget.tally,
      color: widget.color,
      cross: widget.cross,
      stroke: _stroke,
    );
    final box = CustomPaint(size: Size.square(widget.size), painter: painter);
    final onTap = widget.onTap;
    if (onTap == null) return box;
    return GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: box);
  }
}

class UseMarkerPainter extends CustomPainter {
  const UseMarkerPainter({
    required this.shape,
    required this.spent,
    required this.color,
    required this.cross,
    this.tally = false,
    this.stroke,
  }) : super(repaint: stroke);

  final UseMarkerShape shape;
  final bool spent;
  final bool tally;
  final Color color;
  final Color cross;
  final Animation<double>? stroke;

  double get progress => spent ? (stroke?.value ?? 1) : 1;

  bool get crossing => spent && progress < 1;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final t = progress;
    switch (shape) {
      case UseMarkerShape.crossedBox:
        final line = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = color;
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect.deflate(0.5), const Radius.circular(1)),
          line,
        );
        if (!spent) return;
        final mark = Paint()
          ..strokeWidth = 1.6
          ..color = tally ? color : cross;
        final inner = rect.deflate(size.width * 0.19);
        final first = (t * 2).clamp(0.0, 1.0);
        final second = (t * 2 - 1).clamp(0.0, 1.0);
        canvas.drawLine(inner.topLeft, Offset.lerp(inner.topLeft, inner.bottomRight, first)!, mark);
        if (second <= 0) return;
        canvas.drawLine(
          inner.bottomLeft,
          Offset.lerp(inner.bottomLeft, inner.topRight, second)!,
          mark,
        );
      case UseMarkerShape.dot:
        final filled = tally == spent;
        final radius = size.shortestSide / 2 - 1;
        final ring = Paint()
          ..color = color
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke;
        canvas.drawCircle(rect.center, radius, ring);
        final alpha = filled ? (spent ? t : 1.0) : (spent ? 1 - t : 0.0);
        if (alpha <= 0) return;
        canvas.drawCircle(rect.center, radius, Paint()..color = color.withValues(alpha: alpha));
    }
  }

  @override
  bool shouldRepaint(UseMarkerPainter old) =>
      old.shape != shape ||
      old.spent != spent ||
      old.tally != tally ||
      old.color != color ||
      old.cross != cross ||
      old.stroke != stroke;
}

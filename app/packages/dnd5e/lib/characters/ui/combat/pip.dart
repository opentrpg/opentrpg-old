import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/motion/motion_settings.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';

import 'pip_painter.dart';

class Pip extends StatefulWidget {
  const Pip({
    super.key,
    required this.filled,
    required this.color,
    this.size = 24,
    this.animated = true,
  });

  static const strokeDuration = Duration(milliseconds: 200);

  final bool filled;
  final Color color;
  final double size;
  final bool animated;

  @override
  State<Pip> createState() => _PipState();
}

class _PipState extends State<Pip> with SingleTickerProviderStateMixin {
  late final AnimationController _stroke = AnimationController(
    vsync: this,
    duration: Pip.strokeDuration,
    value: 1,
  );

  @override
  void didUpdateWidget(Pip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.filled && !widget.filled && widget.animated && !MotionScope.reducedOf(context)) {
      _stroke.forward(from: 0);
    } else if (widget.filled && _stroke.value != 1) {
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
    return SizedBox.square(
      dimension: widget.size,
      child: CustomPaint(
        painter: PipPainter(
          filled: widget.filled,
          color: widget.color,
          stroke: _stroke,
          rim: context.tokens.oldGold,
        ),
      ),
    );
  }
}

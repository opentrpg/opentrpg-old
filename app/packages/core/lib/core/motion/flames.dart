import 'package:flutter/widgets.dart';

import '../theme/tokens.dart';
import 'flame_painter.dart';
import 'motion_settings.dart';

export 'flame_painter.dart';

class FlameBorder extends StatefulWidget {
  const FlameBorder({
    super.key,
    required this.child,
    required this.active,
    this.color,
    this.inset = 0,
  });

  static const igniteDuration = Duration(milliseconds: 600);
  static const emberPeriod = Duration(milliseconds: 1600);

  final Widget child;
  final bool active;

  final Color? color;

  final double inset;

  @override
  State<FlameBorder> createState() => _FlameBorderState();
}

class _FlameBorderState extends State<FlameBorder> with TickerProviderStateMixin {
  late final AnimationController _ignite = AnimationController(
    vsync: this,
    duration: FlameBorder.igniteDuration,
    reverseDuration: const Duration(milliseconds: 300),
  );
  late final AnimationController _ember = AnimationController(
    vsync: this,
    duration: FlameBorder.emberPeriod,
  );

  @override
  void initState() {
    super.initState();
    _ignite.addStatusListener((status) {
      if (status == AnimationStatus.dismissed) _ember.stop();
    });
  }

  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync(initial: !_initialized);
    _initialized = true;
  }

  @override
  void didUpdateWidget(FlameBorder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) _sync();
  }

  void _sync({bool initial = false}) {
    final reduced = MotionScope.reducedOf(context);
    if (widget.active) {
      if (reduced) {
        _ember.stop();
        _ignite.value = 1;
      } else {
        if (initial && _ignite.value == 0) {
          _ignite.value = 1;
        } else {
          _ignite.forward();
        }
        if (!_ember.isAnimating) _ember.repeat();
      }
    } else {
      if (reduced || initial) {
        _ember.stop();
        _ignite.value = 0;
      } else {
        _ignite.reverse();
      }
    }
  }

  @override
  void dispose() {
    _ignite.dispose();
    _ember.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? context.tokens.ember;
    return CustomPaint(
      foregroundPainter: FlamePainter(
        ignite: _ignite,
        ember: _ember,
        color: color,
        core: Color.lerp(color, const Color(0xFFFFFFFF), 0.6)!,
        inset: widget.inset,
      ),
      child: widget.child,
    );
  }
}

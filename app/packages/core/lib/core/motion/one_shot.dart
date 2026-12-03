import 'package:flutter/widgets.dart';

import 'motion_settings.dart';

abstract class OneShotMotion extends StatefulWidget {
  const OneShotMotion({
    super.key,
    this.trigger,
    this.enabled = true,
    this.playOnMount = false,
    this.onCompleted,
  });

  final Object? trigger;

  final bool enabled;

  final bool playOnMount;

  final VoidCallback? onCompleted;
}

abstract class OneShotMotionState<T extends OneShotMotion> extends State<T>
    with SingleTickerProviderStateMixin {
  Duration get duration;

  late final AnimationController controller = AnimationController(vsync: this, duration: duration);

  bool _first = true;

  bool get playing => controller.isAnimating;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_first) {
      _first = false;
      if (widget.playOnMount) play();
    }
  }

  @override
  void didUpdateWidget(T oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger != null && widget.trigger != oldWidget.trigger) play();
  }

  void play() {
    if (!widget.enabled || MotionScope.reducedOf(context)) {
      controller.value = 1;
      _completed();
      return;
    }
    controller.forward(from: 0).then((_) => _completed(), onError: (_) {});
  }

  void _completed() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onCompleted?.call();
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}

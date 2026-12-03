import 'package:flutter/widgets.dart';
import 'package:opentrpg_core/core/motion/motion_settings.dart';

Widget reducedMotionBuilder(BuildContext context, Widget? child) =>
    MotionScope(reduced: true, child: child ?? const SizedBox.shrink());

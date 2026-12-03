import 'package:material_ui/material_ui.dart';

import 'app_style.dart';
import 'hp_meter.dart';
import 'tokens.dart';

class AmountMeter extends StatelessWidget {
  const AmountMeter({
    super.key,
    required this.current,
    required this.max,
    this.color,
    this.marks = const [],
    this.height,
    this.semanticsLabel,
  });

  final int current;
  final int max;

  final Color? color;

  final List<int> marks;
  final double? height;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final display = context.styleTokens.hpDisplay;
    final painter = HpMeterPainter(
      display: display,
      boxes: HpMeter.boxesFor(max),
      filled: HpMeter.filledBoxes(current, max),
      fraction: max <= 0 ? 0 : (current / max).clamp(0.0, 1.0),
      color: color ?? tokens.bone,
      track: tokens.rune,
    );
    return Semantics(
      label: semanticsLabel,
      value: '$current/$max',
      child: SizedBox(
        height: height ?? (display == HpDisplay.boxes ? 10 : 8),
        width: double.infinity,
        child: LayoutBuilder(
          builder: (context, constraints) => Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.none,
            children: [
              CustomPaint(painter: painter),
              for (final at in marks)
                if (max > 0 && at > 0 && at < max)
                  Positioned(
                    left: constraints.maxWidth * at / max - 1,
                    top: -2,
                    bottom: -2,
                    child: ColoredBox(color: tokens.bone, child: const SizedBox(width: 2)),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

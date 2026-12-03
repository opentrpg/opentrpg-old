import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/motion/motion_settings.dart';
import 'dice_pack.dart';
import 'die_painter.dart';
import 'dice_throws.dart';
import 'throw_painter.dart';
import 'throw_simulation.dart';

export 'dice_throws.dart';
export 'throw_simulation.dart';

class DiceThrowLayer extends ConsumerStatefulWidget {
  const DiceThrowLayer({super.key, required this.child});

  final Widget child;

  static const linger = Duration(milliseconds: 1800);
  static const fade = Duration(milliseconds: 400);

  @override
  ConsumerState<DiceThrowLayer> createState() => _DiceThrowLayerState();
}

class _DiceThrowLayerState extends ConsumerState<DiceThrowLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController.unbounded(vsync: this);
  DiceThrow? _throw;
  List<List<ThrowFrame>> _paths = const [];
  Size _size = Size.zero;
  double _radius = 0;

  @override
  void initState() {
    super.initState();
    ref.listenManual<DiceThrow?>(diceThrowsProvider, (_, next) {
      if (next != null && ref.read(diceThreeDProvider)) _start(next);
    });
  }

  void _start(DiceThrow roll) {
    if (_size.isEmpty) return;
    final pack = ref.read(dicePackProvider).value;
    final painter = DiePainter(
      pack: pack,
      body: Colors.white,
      ink: Colors.black,
      edge: Colors.black,
      shadow: Colors.black,
    );
    _radius = (_size.shortestSide * 0.075).clamp(26.0, 46.0);
    final random = math.Random();
    final reduced = MotionScope.reducedOf(context);
    final paths = <List<ThrowFrame>>[];
    for (var i = 0; i < roll.dice.length; i++) {
      final resting = painter.resting(roll.dice[i]);
      if (reduced) {
        final x = _size.width / 2 + (i - (roll.dice.length - 1) / 2) * _radius * 2.4;
        paths.add([ThrowFrame(Offset(x, _size.height * 0.42), 0, resting)]);
      } else {
        paths.add(simulateThrow(size: _size, radius: _radius, resting: resting, random: random));
      }
    }
    setState(() {
      _throw = roll;
      _paths = paths;
    });
    _clock
      ..stop()
      ..value = 0
      ..animateTo(_endSeconds, duration: Duration(milliseconds: (_endSeconds * 1000).round()));
  }

  double get _restSeconds => _paths.isEmpty ? 0 : _paths.map((p) => p.length).reduce(math.max) / 60;
  double get _endSeconds =>
      _restSeconds + (DiceThrowLayer.linger + DiceThrowLayer.fade).inMilliseconds / 1000;

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final pack = ref.watch(dicePackProvider).value;
    return LayoutBuilder(
      builder: (context, constraints) {
        _size = constraints.biggest;
        return Stack(
          children: [
            widget.child,
            if (_throw != null)
              Positioned.fill(
                child: IgnorePointer(
                  child: Material(
                    type: MaterialType.transparency,
                    child: AnimatedBuilder(
                      animation: _clock,
                      builder: (context, _) {
                        final t = _clock.value;
                        if (t >= _endSeconds) return const SizedBox.shrink();
                        final fadeStart = _endSeconds - DiceThrowLayer.fade.inMilliseconds / 1000;
                        final opacity = t <= fadeStart
                            ? 1.0
                            : (1 - (t - fadeStart) / (_endSeconds - fadeStart)).clamp(0.0, 1.0);
                        final frames = [
                          for (final path in _paths)
                            path[math.min((t * 60).floor(), path.length - 1)],
                        ];
                        final stopped = t >= _restSeconds;
                        return Stack(
                          key: const Key('dice-throw'),
                          children: [
                            Positioned.fill(
                              child: CustomPaint(
                                painter: ThrowPainter(
                                  dice: _throw!.dice,
                                  frames: frames,
                                  radius: _radius,
                                  opacity: opacity,
                                  painter: DiePainter(
                                    pack: pack,
                                    body: scheme.secondaryContainer,
                                    ink: scheme.onSecondaryContainer,
                                    edge: scheme.outline,
                                    shadow: scheme.shadow,
                                  ),
                                ),
                              ),
                            ),
                            if (stopped) _total(context, frames, opacity),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _total(BuildContext context, List<ThrowFrame> frames, double opacity) {
    final theme = Theme.of(context);
    final top = frames.map((f) => f.position.dy).reduce(math.min) - _radius * 2.1;
    final x = frames.map((f) => f.position.dx).reduce((a, b) => a + b) / frames.length;
    final label = _throw!.label;
    return Positioned(
      left: (x - 120).clamp(8.0, math.max(8.0, _size.width - 248)),
      top: top.clamp(8.0, math.max(8.0, _size.height - 60)),
      width: 240,
      child: Opacity(
        opacity: opacity,
        child: Center(
          child: DecoratedBox(
            key: const Key('dice-throw-total'),
            decoration: BoxDecoration(
              color: theme.colorScheme.inverseSurface,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: Text(
                [if (label != null && label.isNotEmpty) label, '${_throw!.total}'].join(': '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onInverseSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

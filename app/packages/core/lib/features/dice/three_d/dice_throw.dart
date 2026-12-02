import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/motion/motion_settings.dart';
import '../domain/dice_expression.dart';
import 'dice_pack.dart';
import 'die_painter.dart';
import 'geometry.dart';

/// A roll to throw across the screen: the dice and the total to show once
/// they stop. [id] tells two equal rolls apart.
class DiceThrow {
  const DiceThrow({required this.id, required this.dice, required this.total, this.label});

  final int id;
  final List<TrayDie> dice;
  final int total;
  final String? label;
}

/// The last roll to throw; [DiceController.record] sets it, so every roll of
/// the app (sheet, dice tray, typed rolls) is thrown.
class DiceThrows extends Notifier<DiceThrow?> {
  var _next = 0;

  @override
  DiceThrow? build() => null;

  void add(DiceResult result, {String? label}) {
    final dice = trayDice(result);
    if (dice.isEmpty) return;
    state = DiceThrow(id: _next++, dice: dice, total: result.total, label: label);
  }
}

final diceThrowsProvider = NotifierProvider<DiceThrows, DiceThrow?>(DiceThrows.new);

/// Where one die is at a frame of its throw.
class ThrowFrame {
  const ThrowFrame(this.position, this.height, this.rotation);

  /// On the table, in pixels.
  final Offset position;

  /// Above the table, in radii (0 on it).
  final double height;
  final Mat3 rotation;
}

/// The throw of one die, worked out whole before it is drawn: it comes from
/// the viewer at the bottom of the screen, falls on the table, bounces off
/// the edges and rolls to a stop. Its turning is integrated backwards from
/// the face it must show, so it rolls with its motion and still lands on the
/// result.
List<ThrowFrame> simulateThrow({
  required Size size,
  required double radius,
  required Mat3 resting,
  required math.Random random,
  double fps = 60,
}) {
  final dt = 1 / fps;
  var position = Offset(size.width * (0.3 + 0.4 * random.nextDouble()), size.height + radius);
  final angle = -math.pi / 2 + (random.nextDouble() - 0.5) * 1.3;
  final speed = math.max(size.height, 500) * (1.1 + 0.5 * random.nextDouble());
  var velocity = Offset(math.cos(angle), math.sin(angle)) * speed;
  var height = 7.0, climb = -2.0;
  const gravity = -38.0;
  final spinAxis = Vec3(random.nextDouble() - 0.5, random.nextDouble() - 0.5, random.nextDouble() - 0.5);
  final airSpin = 9 + 5 * random.nextDouble();

  final positions = <Offset>[];
  final heights = <double>[];
  final turns = <Mat3>[]; // How it turns between this frame and the next.
  var inside = false;
  for (var step = 0; step < fps * 4; step++) {
    positions.add(position);
    heights.add(height);
    // In the air it tumbles; on the table it rolls along its way.
    final moving = velocity.distance;
    final onTable = height <= 0.001;
    final rollAxis = Vec3(velocity.dy, velocity.dx, 0);
    turns.add(
      onTable
          ? (moving > 1 ? Mat3.rotation(rollAxis, moving / radius * 0.8 * dt) : Mat3.identity)
          : Mat3.rotation(spinAxis, airSpin * dt) *
                (moving > 1 ? Mat3.rotation(rollAxis, moving / radius * 0.4 * dt) : Mat3.identity),
    );
    if (onTable && moving < 4) break;

    climb += gravity * dt;
    height += climb * dt;
    if (height <= 0) {
      height = 0;
      // Each bounce keeps less of the fall and rubs off some speed.
      climb = climb.abs() > 3 ? -climb * 0.38 : 0;
      velocity *= 0.82;
    }
    if (height == 0) {
      final slowed = math.max(0.0, moving - (260 + moving * 1.6) * dt);
      velocity = moving == 0 ? Offset.zero : velocity / moving * slowed;
    }
    position += velocity * dt;
    // The edges of the screen are walls once the die is in.
    if (position.dy < size.height - radius) inside = true;
    if (inside) {
      final margin = radius * 1.1;
      if (position.dx < margin || position.dx > size.width - margin) {
        velocity = Offset(-velocity.dx * 0.65, velocity.dy);
        position = Offset(position.dx.clamp(margin, size.width - margin), position.dy);
      }
      if (position.dy < margin || position.dy > size.height - margin) {
        velocity = Offset(velocity.dx, -velocity.dy * 0.65);
        position = Offset(position.dx, position.dy.clamp(margin, size.height - margin));
      }
    }
  }

  // Backwards from rest: each frame is the next one turned back.
  final rotations = List<Mat3>.filled(positions.length, resting);
  for (var i = positions.length - 2; i >= 0; i--) {
    rotations[i] = _transpose(turns[i]) * rotations[i + 1];
  }
  return [for (var i = 0; i < positions.length; i++) ThrowFrame(positions[i], heights[i], rotations[i])];
}

Mat3 _transpose(Mat3 m) => Mat3(Vec3(m.r0.x, m.r1.x, m.r2.x), Vec3(m.r0.y, m.r1.y, m.r2.y), Vec3(m.r0.z, m.r1.z, m.r2.z));

/// Over the whole app: throws each roll of [diceThrowsProvider] across the
/// screen and, once the dice stop, shows the total beside them for a moment.
/// Never takes a tap. Off with "Dados en 3D"; with reduced motion the dice
/// appear already at rest.
class DiceThrowLayer extends ConsumerStatefulWidget {
  const DiceThrowLayer({super.key, required this.child});

  final Widget child;

  /// How long the dice and the total stay once they stop.
  static const linger = Duration(milliseconds: 1800);
  static const fade = Duration(milliseconds: 400);

  @override
  ConsumerState<DiceThrowLayer> createState() => _DiceThrowLayerState();
}

class _DiceThrowLayerState extends ConsumerState<DiceThrowLayer> with SingleTickerProviderStateMixin {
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
    final painter = DiePainter(pack: pack, body: Colors.white, ink: Colors.black, edge: Colors.black, shadow: Colors.black);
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
                      final opacity = t <= fadeStart ? 1.0 : (1 - (t - fadeStart) / (_endSeconds - fadeStart)).clamp(0.0, 1.0);
                      final frames = [for (final path in _paths) path[math.min((t * 60).floor(), path.length - 1)]];
                      final stopped = t >= _restSeconds;
                      return Stack(
                        key: const Key('dice-throw'),
                        children: [
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _ThrowPainter(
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

  /// The total, above the dice once they stop.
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

class _ThrowPainter extends CustomPainter {
  _ThrowPainter({required this.dice, required this.frames, required this.radius, required this.opacity, required this.painter});

  final List<TrayDie> dice;
  final List<ThrowFrame> frames;
  final double radius;
  final double opacity;
  final DiePainter painter;

  @override
  void paint(Canvas canvas, Size size) {
    final units = dice.any((d) => d.tens);
    // Shadows first, then the dice lowest to highest.
    final order = [for (var i = 0; i < dice.length; i++) i]..sort((a, b) => frames[a].height.compareTo(frames[b].height));
    for (final i in order) {
      painter.paintShadow(canvas, frames[i].position, radius, frames[i].height, opacity);
    }
    for (final i in order) {
      final frame = frames[i];
      // Higher is closer to the viewer: bigger, and a little up the screen.
      final scale = 1 + frame.height * 0.22;
      painter.paint(
        canvas,
        dice[i],
        frame.position - Offset(0, frame.height * radius * 0.35),
        radius * scale,
        frame.rotation,
        opacity: opacity,
        units: units && dice[i].sides == 10,
      );
    }
  }

  @override
  bool shouldRepaint(_ThrowPainter old) => true;
}

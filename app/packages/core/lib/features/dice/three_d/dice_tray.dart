import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/dice_expression.dart';
import 'dice_pack.dart';
import 'geometry.dart';

/// One die on the tray: what it shows and which face ends up on top.
class TrayDie {
  const TrayDie({required this.sides, required this.value, this.kept = true, this.tens = false});

  /// 4, 6, 8, 10, 12, 20, or 100 for the tens die of a d100.
  final int sides;

  /// The face that comes up (the tens die: 0, 10 … 90).
  final int value;
  final bool kept;
  final bool tens;
}

/// The dice of [result] that have a 3D die, in order: a d100 becomes its
/// tens die and a d10 for the units. Others (d2, d3…) are left out.
List<TrayDie> trayDice(DiceResult result, {int max = 8}) {
  final dice = <TrayDie>[];
  for (final piece in result.pieces) {
    for (final die in piece.dice) {
      if (die.sides == 100) {
        final rest = die.value % 100;
        dice
          ..add(TrayDie(sides: 100, value: rest ~/ 10 * 10, kept: die.kept, tens: true))
          ..add(TrayDie(sides: 10, value: rest % 10 == 0 ? 10 : rest % 10, kept: die.kept));
      } else if (builtInSides.contains(die.sides)) {
        dice.add(TrayDie(sides: die.sides, value: die.value, kept: die.kept));
      }
    }
  }
  return dice.length > max ? dice.sublist(0, max) : dice;
}

/// The thrown dice, falling from the viewer onto the screen, tumbling and
/// coming to rest with their result on top. The result is decided before:
/// the animation only lands on it. Uses the loaded [dicePackProvider] when
/// there is one; under reduced motion the dice are shown already at rest.
class DiceTray extends ConsumerStatefulWidget {
  const DiceTray({super.key, required this.dice, this.height = 150});

  final List<TrayDie> dice;
  final double height;

  static const duration = Duration(milliseconds: 1300);

  @override
  ConsumerState<DiceTray> createState() => _DiceTrayState();
}

class _DiceTrayState extends ConsumerState<DiceTray> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: DiceTray.duration);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _controller.value = 1;
    } else if (!_controller.isAnimating && _controller.value == 0) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final pack = ref.watch(dicePackProvider).value;
    return SizedBox(
      key: const Key('dice-tray'),
      height: widget.height,
      width: double.infinity,
      child: CustomPaint(
        painter: _TrayPainter(
          dice: widget.dice,
          progress: _controller,
          pack: pack,
          body: scheme.secondaryContainer,
          ink: scheme.onSecondaryContainer,
          edge: scheme.outline,
          shadow: scheme.shadow,
        ),
      ),
    );
  }
}

/// Light from the upper left, in front.
final _light = const Vec3(-0.45, 0.6, 1).normalized;

double _shade(Vec3 normal) => 0.5 + 0.5 * math.max(0, normal.dot(_light));

class _TrayPainter extends CustomPainter {
  _TrayPainter({
    required this.dice,
    required this.progress,
    required this.pack,
    required this.body,
    required this.ink,
    required this.edge,
    required this.shadow,
  }) : super(repaint: progress);

  final List<TrayDie> dice;
  final Animation<double> progress;
  final DicePack? pack;
  final Color body;
  final Color ink;
  final Color edge;
  final Color shadow;

  static const _focal = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (dice.isEmpty) return;
    final n = dice.length;
    final columns = math.min(n, 4);
    final rows = (n / columns).ceil();
    final cell = math.min(size.width / columns, size.height / rows);
    final radius = cell * 0.36;
    for (var i = 0; i < n; i++) {
      final die = dice[i];
      final row = i ~/ columns, column = i % columns;
      final inRow = row == rows - 1 ? n - row * columns : columns;
      final slot = Offset(
        size.width / 2 + (column - (inRow - 1) / 2) * cell,
        size.height / 2 + (row - (rows - 1) / 2) * cell,
      );
      // Each die starts a little after the one before.
      final start = i * 0.05;
      final t = ((progress.value - start) / (1 - start * 1.0)).clamp(0.0, 1.0);
      _paintDie(canvas, die, slot, radius, t, i);
    }
  }

  void _paintDie(Canvas canvas, TrayDie die, Offset slot, double radius, double t, int index) {
    final random = math.Random(die.sides * 131 + die.value * 17 + index * 7919);
    final eased = Curves.easeOutCubic.transform(t);
    // Falls from the viewer: large at first, then a bounce on the table.
    final fall = math.pow(1 - eased, 2).toDouble();
    final bounce = t < 0.6 ? 0.0 : 0.08 * math.sin((t - 0.6) / 0.4 * math.pi) * (1 - t) * 2.5;
    final scale = 1 + 1.4 * fall + bounce;
    final from = Offset(random.nextDouble() * 2 - 1, random.nextDouble() * 0.6 + 0.4) * radius * 3;
    final center = slot + from * fall;
    final axis = Vec3(random.nextDouble() - 0.5, random.nextDouble() - 0.5, random.nextDouble() - 0.5);
    final turns = 2 + random.nextInt(2) + random.nextDouble();
    final tumble = Mat3.rotation(axis, turns * 2 * math.pi * (1 - eased));
    final opacity = die.kept ? 1.0 : 0.45;

    // Its shadow on the table, sharper as it lands.
    canvas.drawOval(
      Rect.fromCenter(center: slot + Offset(0, radius * 0.85), width: radius * 1.8, height: radius * 0.45),
      Paint()
        ..color = shadow.withValues(alpha: 0.25 * opacity * (0.3 + 0.7 * eased))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );

    Offset project(Vec3 p) {
      final k = _focal / (_focal - p.z);
      return center + Offset(p.x, -p.y) * radius * scale * k;
    }

    final packDie = pack?.dice[die.sides];
    if (packDie != null && pack != null) {
      final read = packDie.reads[die.value]!;
      final (right, up) = faceAxes(read, const Vec3(0, 1, 0.3));
      var rest = Mat3.toAxes(right, up, read);
      // A d4 read at a corner, seen from that corner, shows only dark slopes:
      // tilted a little, the corner stays on top and its faces catch light.
      if (die.sides == 4) rest = Mat3.rotation(const Vec3(1, 0, 0), -0.6) * rest;
      final rotation = rest * tumble;
      _paintPackDie(canvas, packDie, pack!.texture, rotation, project, opacity);
      return;
    }
    final shape = die.tens
        ? builtInDie(10, labels: (v) => '${v % 10}0')
        : die.sides == 100
        ? builtInDie(10)
        : builtInDie(die.sides);
    final faceValue = die.tens ? (die.value == 0 ? 10 : die.value ~/ 10) : die.value;
    final rotation = shape.face(faceValue).restingRotation * tumble;
    _paintShape(canvas, shape, rotation, project, opacity, units: die.sides == 10 && dice.any((d) => d.tens));
  }

  void _paintShape(
    Canvas canvas,
    DieShape shape,
    Mat3 rotation,
    Offset Function(Vec3) project,
    double opacity, {
    bool units = false,
  }) {
    final visible = <(DieFace, Vec3)>[];
    for (final face in shape.faces) {
      final normal = rotation.apply(face.normal);
      if (normal.z > 0.02) visible.add((face, normal));
    }
    visible.sort((a, b) => rotation.apply(a.$1.center).z.compareTo(rotation.apply(b.$1.center).z));
    final edgePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeJoin = StrokeJoin.round
      ..color = edge.withValues(alpha: opacity);
    for (final (face, normal) in visible) {
      final path = Path()..addPolygon([for (final p in face.polygon) project(rotation.apply(p))], true);
      final light = _shade(normal);
      final fill = Color.lerp(Colors.black, body, light)!.withValues(alpha: opacity);
      canvas
        ..drawPath(path, Paint()..color = fill)
        ..drawPath(path, edgePaint);
      if (normal.z > 0.25) {
        var label = face.label;
        if (units && face.value == 10) label = '0';
        _paintLabel(canvas, face, rotation, project, label, shape.sides, opacity * math.min(1, normal.z * 1.6));
      }
    }
  }

  void _paintLabel(
    Canvas canvas,
    DieFace face,
    Mat3 rotation,
    Offset Function(Vec3) project,
    String label,
    int sides,
    double opacity,
  ) {
    const font = 20.0;
    // One pixel of text is this much of the die.
    final unit = face.inradius * (label.length > 1 ? 0.75 : 0.95) / font;
    final origin = project(rotation.apply(face.center));
    final ex = project(rotation.apply(face.center + face.right * unit)) - origin;
    final ey = project(rotation.apply(face.center - face.up * unit)) - origin;
    final painter = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          fontSize: font,
          height: 1,
          fontWeight: FontWeight.w700,
          color: ink.withValues(alpha: opacity),
          // 6 and 9 underlined, where they could be mistaken.
          decoration: sides >= 8 && (label == '6' || label == '9') ? TextDecoration.underline : null,
          decorationColor: ink.withValues(alpha: opacity),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    canvas
      ..save()
      ..transform(Float64List.fromList([ex.dx, ex.dy, 0, 0, ey.dx, ey.dy, 0, 0, 0, 0, 1, 0, origin.dx, origin.dy, 0, 1]));
    painter.paint(canvas, Offset(-painter.width / 2, -painter.height / 2));
    canvas.restore();
    painter.dispose();
  }

  void _paintPackDie(
    Canvas canvas,
    PackDie die,
    ui.Image texture,
    Mat3 rotation,
    Offset Function(Vec3) project,
    double opacity,
  ) {
    final turned = [for (final p in die.positions) rotation.apply(p)];
    final screen = [for (final p in turned) project(p)];
    final order = <(int, double)>[];
    for (var t = 0; t < die.triangles.length; t += 3) {
      final a = turned[die.triangles[t]], b = turned[die.triangles[t + 1]], c = turned[die.triangles[t + 2]];
      final normal = (b - a).cross(c - a);
      if (normal.z <= 0) continue;
      order.add((t, (a.z + b.z + c.z) / 3));
    }
    order.sort((x, y) => x.$2.compareTo(y.$2));
    final positions = <Offset>[];
    final uvs = <Offset>[];
    final colors = <Color>[];
    final w = texture.width.toDouble(), h = texture.height.toDouble();
    for (final (t, _) in order) {
      final a = turned[die.triangles[t]], b = turned[die.triangles[t + 1]], c = turned[die.triangles[t + 2]];
      final light = _shade((b - a).cross(c - a).normalized);
      final color = Color.fromRGBO((255 * light).round(), (255 * light).round(), (255 * light).round(), opacity);
      for (var k = 0; k < 3; k++) {
        final i = die.triangles[t + k];
        positions.add(screen[i]);
        uvs.add(Offset(die.uvs[2 * i] * w, die.uvs[2 * i + 1] * h));
        colors.add(color);
      }
    }
    if (positions.isEmpty) return;
    final vertices = ui.Vertices(ui.VertexMode.triangles, positions, textureCoordinates: uvs, colors: colors);
    canvas.drawVertices(
      vertices,
      BlendMode.modulate,
      Paint()..shader = ImageShader(texture, TileMode.clamp, TileMode.clamp, Float64List.fromList(Matrix4.identity().storage)),
    );
    vertices.dispose();
  }

  @override
  bool shouldRepaint(_TrayPainter old) =>
      old.dice != dice || old.pack != pack || old.body != body || old.ink != ink;
}

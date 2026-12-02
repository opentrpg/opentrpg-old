import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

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

/// Light from the upper left, in front.
final _light = const Vec3(-0.45, 0.6, 1).normalized;

double _shade(Vec3 normal) => 0.5 + 0.5 * math.max(0, normal.dot(_light));

/// Draws one die of the throw: built-in from its geometry, or from the
/// [pack] when it has that die.
class DiePainter {
  const DiePainter({
    required this.pack,
    required this.body,
    required this.ink,
    required this.edge,
    required this.shadow,
  });

  final DicePack? pack;
  final Color body;
  final Color ink;
  final Color edge;
  final Color shadow;

  static const _focal = 4.0;

  /// The rotation that shows [die]'s result to the viewer.
  Mat3 resting(TrayDie die) {
    final packDie = pack?.dice[die.sides];
    if (packDie != null) {
      final read = packDie.reads[die.value]!;
      final (right, up) = faceAxes(read, const Vec3(0, 1, 0.3));
      final rest = Mat3.toAxes(right, up, read);
      // A d4 read at a corner, seen from that corner, shows only dark slopes:
      // tilted a little, the corner stays on top and its faces catch light.
      return die.sides == 4 ? Mat3.rotation(const Vec3(1, 0, 0), -0.6) * rest : rest;
    }
    final shape = _shape(die);
    return shape.face(_faceValue(die)).restingRotation;
  }

  DieShape _shape(TrayDie die) => die.tens
      ? builtInDie(10, labels: (v) => '${v % 10}0')
      : die.sides == 100
      ? builtInDie(10)
      : builtInDie(die.sides);

  int _faceValue(TrayDie die) => die.tens ? (die.value == 0 ? 10 : die.value ~/ 10) : die.value;

  /// Its shadow on the table under [ground], softer while it is [height]
  /// above it (in radii).
  void paintShadow(Canvas canvas, Offset ground, double radius, double height, double opacity) {
    final lift = height.clamp(0.0, 6.0);
    canvas.drawOval(
      Rect.fromCenter(
        center: ground + Offset(radius * (0.2 + lift * 0.25), radius * (0.75 + lift * 0.35)),
        width: radius * (1.9 + lift * 0.15),
        height: radius * (0.7 + lift * 0.08),
      ),
      Paint()
        ..color = shadow.withValues(alpha: 0.3 * opacity / (1 + lift * 0.4))
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 3 + lift * 3),
    );
  }

  /// [die] at [center], [radius] pixels to its farthest corner, turned by
  /// [rotation] (the model to the screen).
  void paint(Canvas canvas, TrayDie die, Offset center, double radius, Mat3 rotation, {double opacity = 1, bool units = false}) {
    Offset project(Vec3 p) {
      final k = _focal / (_focal - p.z);
      return center + Offset(p.x, -p.y) * radius * k;
    }

    final faded = die.kept ? opacity : opacity * 0.45;
    final packDie = pack?.dice[die.sides];
    if (packDie != null && pack != null) {
      _paintPackDie(canvas, packDie, pack!.texture, rotation, project, faded);
    } else {
      _paintShape(canvas, _shape(die), rotation, project, faded, units: units);
    }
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

}

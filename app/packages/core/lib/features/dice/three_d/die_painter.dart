import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import 'dice_pack.dart';
import 'pack_die_painter.dart';
import 'geometry.dart';
import 'tray_dice.dart';

export 'tray_dice.dart';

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

  Mat3 resting(TrayDie die) {
    final packDie = pack?.dice[die.sides];
    if (packDie != null) {
      final read = packDie.reads[die.value]!;
      final (right, up) = faceAxes(read, const Vec3(0, 1, 0.3));
      final rest = Mat3.toAxes(right, up, read);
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

  void paint(
    Canvas canvas,
    TrayDie die,
    Offset center,
    double radius,
    Mat3 rotation, {
    double opacity = 1,
    bool units = false,
  }) {
    Offset project(Vec3 p) {
      final k = _focal / (_focal - p.z);
      return center + Offset(p.x, -p.y) * radius * k;
    }

    final faded = die.kept ? opacity : opacity * 0.45;
    final packDie = pack?.dice[die.sides];
    if (packDie != null && pack != null) {
      paintPackDie(canvas, packDie, pack!.texture, rotation, project, faded);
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
      final path = Path()
        ..addPolygon([for (final p in face.polygon) project(rotation.apply(p))], true);
      final light = dieShade(normal);
      final fill = Color.lerp(Colors.black, body, light)!.withValues(alpha: opacity);
      canvas
        ..drawPath(path, Paint()..color = fill)
        ..drawPath(path, edgePaint);
      if (normal.z > 0.25) {
        var label = face.label;
        if (units && face.value == 10) label = '0';
        _paintLabel(
          canvas,
          face,
          rotation,
          project,
          label,
          shape.sides,
          opacity * math.min(1, normal.z * 1.6),
        );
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
          decoration: sides >= 8 && (label == '6' || label == '9')
              ? TextDecoration.underline
              : null,
          decorationColor: ink.withValues(alpha: opacity),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    canvas
      ..save()
      ..transform(
        Float64List.fromList([
          ex.dx,
          ex.dy,
          0,
          0,
          ey.dx,
          ey.dy,
          0,
          0,
          0,
          0,
          1,
          0,
          origin.dx,
          origin.dy,
          0,
          1,
        ]),
      );
    painter.paint(canvas, Offset(-painter.width / 2, -painter.height / 2));
    canvas.restore();
    painter.dispose();
  }
}

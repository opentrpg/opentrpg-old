import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'dice_pack.dart';
import 'geometry.dart';

final _light = const Vec3(-0.45, 0.6, 1).normalized;

double dieShade(Vec3 normal) => 0.5 + 0.5 * math.max(0, normal.dot(_light));

void paintPackDie(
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
    final a = turned[die.triangles[t]],
        b = turned[die.triangles[t + 1]],
        c = turned[die.triangles[t + 2]];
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
    final a = turned[die.triangles[t]],
        b = turned[die.triangles[t + 1]],
        c = turned[die.triangles[t + 2]];
    final light = dieShade((b - a).cross(c - a).normalized);
    final color = Color.fromRGBO(
      (255 * light).round(),
      (255 * light).round(),
      (255 * light).round(),
      opacity,
    );
    for (var k = 0; k < 3; k++) {
      final i = die.triangles[t + k];
      positions.add(screen[i]);
      uvs.add(Offset(die.uvs[2 * i] * w, die.uvs[2 * i + 1] * h));
      colors.add(color);
    }
  }
  if (positions.isEmpty) return;
  final vertices = ui.Vertices(
    ui.VertexMode.triangles,
    positions,
    textureCoordinates: uvs,
    colors: colors,
  );
  canvas.drawVertices(
    vertices,
    BlendMode.modulate,
    Paint()
      ..shader = ImageShader(
        texture,
        TileMode.clamp,
        TileMode.clamp,
        Float64List.fromList(Matrix4.identity().storage),
      ),
  );
  vertices.dispose();
}

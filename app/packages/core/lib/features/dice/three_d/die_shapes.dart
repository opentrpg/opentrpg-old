import 'dart:math' as math;

import 'geometry.dart';

class DieFace {
  DieFace({required this.polygon, required this.normal, required this.value, required this.label}) {
    center = polygon.reduce((a, b) => a + b) * (1 / polygon.length);
    final distances = [for (final p in polygon) (p - center).length];
    final far = distances.reduce(math.max);
    final regular = distances.every((d) => (d - far).abs() < 1e-3);
    final toward = regular && polygon.length.isEven
        ? (polygon[0] + polygon[1]) * 0.5
        : polygon[distances.indexOf(far)];
    final (r, u) = faceAxes(normal, toward - center);
    right = r;
    up = u;
    inradius = distances.reduce(math.min) * math.cos(math.pi / polygon.length);
  }

  final List<Vec3> polygon;
  final Vec3 normal;
  final int value;
  final String label;
  late final Vec3 center;
  late final Vec3 right;
  late final Vec3 up;
  late final double inradius;

  Mat3 get restingRotation => Mat3.toAxes(right, up, normal);
}

class DieShape {
  const DieShape(this.sides, this.faces);

  final int sides;
  final List<DieFace> faces;

  DieFace face(int value) => faces.firstWhere((f) => f.value == value);
}

List<(List<Vec3>, Vec3)> convexFaces(List<Vec3> points) {
  const eps = 1e-6;
  final faces = <(List<Vec3>, Vec3)>[];
  final n = points.length;
  for (var i = 0; i < n; i++) {
    for (var j = i + 1; j < n; j++) {
      for (var k = j + 1; k < n; k++) {
        var normal = (points[j] - points[i]).cross(points[k] - points[i]);
        if (normal.length < eps) continue;
        normal = normal.normalized;
        final d = normal.dot(points[i]);
        var above = 0, below = 0;
        for (final p in points) {
          final s = normal.dot(p) - d;
          if (s > eps) above++;
          if (s < -eps) below++;
        }
        if (above > 0 && below > 0) continue;
        if (above > 0) normal = -normal;
        if (faces.any((f) => f.$2.dot(normal) > 1 - 1e-6)) continue;
        final dd = normal.dot(points[i]);
        final on = [
          for (final p in points)
            if ((normal.dot(p) - dd).abs() < 1e-5) p,
        ];
        final center = on.reduce((a, b) => a + b) * (1 / on.length);
        final (right, up) = faceAxes(normal, on.first - center);
        double angle(Vec3 p) => math.atan2((p - center).dot(up), (p - center).dot(right));
        on.sort((a, b) => angle(a).compareTo(angle(b)));
        faces.add((on, normal));
      }
    }
  }
  return faces;
}

const _phi = 1.6180339887498949;

List<Vec3> _corners(int sides) {
  switch (sides) {
    case 4:
      return const [Vec3(1, 1, 1), Vec3(1, -1, -1), Vec3(-1, 1, -1), Vec3(-1, -1, 1)];
    case 6:
      return [
        for (final x in [-1.0, 1.0])
          for (final y in [-1.0, 1.0])
            for (final z in [-1.0, 1.0]) Vec3(x, y, z),
      ];
    case 8:
      return const [
        Vec3(1, 0, 0),
        Vec3(-1, 0, 0),
        Vec3(0, 1, 0),
        Vec3(0, -1, 0),
        Vec3(0, 0, 1),
        Vec3(0, 0, -1),
      ];
    case 10:
      const h = 1.0;
      final c = math.cos(math.pi / 5);
      final a = h * (1 - c) / (1 + c);
      return [
        const Vec3(0, 0, h),
        const Vec3(0, 0, -h),
        for (var k = 0; k < 10; k++)
          Vec3(
            math.cos(k * math.pi / 5) * 0.95,
            math.sin(k * math.pi / 5) * 0.95,
            k.isEven ? a : -a,
          ),
      ];
    case 12:
      const p = _phi, q = 1 / _phi;
      return [
        for (final x in [-1.0, 1.0])
          for (final y in [-1.0, 1.0])
            for (final z in [-1.0, 1.0]) Vec3(x, y, z),
        for (final a in [-1.0, 1.0])
          for (final b in [-1.0, 1.0]) ...[
            Vec3(0, a * q, b * p),
            Vec3(a * q, b * p, 0),
            Vec3(a * p, 0, b * q),
          ],
      ];
    case 20:
      const p = _phi;
      return [
        for (final a in [-1.0, 1.0])
          for (final b in [-1.0, 1.0]) ...[Vec3(0, a, b * p), Vec3(a, b * p, 0), Vec3(b * p, 0, a)],
      ];
  }
  throw ArgumentError.value(sides, 'sides', 'No hay dado 3D de $sides caras');
}

const builtInSides = {4, 6, 8, 10, 12, 20};

final _shapes = <String, DieShape>{};

DieShape builtInDie(int sides, {String Function(int value)? labels}) {
  final key = '$sides${labels == null ? '' : '-${labels(1)}'}';
  return _shapes.putIfAbsent(key, () {
    final corners = _corners(sides);
    final far = corners.map((c) => c.length).reduce(math.max);
    final scaled = [for (final c in corners) c * (1 / far)];
    final hull = convexFaces(scaled);
    hull.sort((a, b) {
      final dz = b.$2.z.compareTo(a.$2.z);
      if (dz.abs() > 0 && (a.$2.z - b.$2.z).abs() > 1e-6) return dz;
      return math.atan2(a.$2.y, a.$2.x).compareTo(math.atan2(b.$2.y, b.$2.x));
    });
    final values = List<int?>.filled(hull.length, null);
    var next = 1;
    for (var i = 0; i < hull.length; i++) {
      if (values[i] != null) continue;
      values[i] = next;
      if (sides != 4) {
        final opposite = hull.indexWhere((f) => f.$2.dot(hull[i].$2) < -1 + 1e-6);
        if (opposite >= 0) values[opposite] = sides + 1 - next;
      }
      next++;
      while (values.contains(next)) {
        next++;
      }
    }
    String label(int v) => labels?.call(v) ?? '$v';
    return DieShape(sides, [
      for (var i = 0; i < hull.length; i++)
        DieFace(
          polygon: hull[i].$1,
          normal: hull[i].$2,
          value: values[i]!,
          label: label(values[i]!),
        ),
    ]);
  });
}

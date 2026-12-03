import 'dart:math' as math;

export 'die_shapes.dart';

class Vec3 {
  const Vec3(this.x, this.y, this.z);

  final double x;
  final double y;
  final double z;

  Vec3 operator +(Vec3 o) => Vec3(x + o.x, y + o.y, z + o.z);
  Vec3 operator -(Vec3 o) => Vec3(x - o.x, y - o.y, z - o.z);
  Vec3 operator *(double k) => Vec3(x * k, y * k, z * k);
  Vec3 operator -() => Vec3(-x, -y, -z);

  double dot(Vec3 o) => x * o.x + y * o.y + z * o.z;
  Vec3 cross(Vec3 o) => Vec3(y * o.z - z * o.y, z * o.x - x * o.z, x * o.y - y * o.x);
  double get length => math.sqrt(dot(this));
  Vec3 get normalized {
    final l = length;
    return l == 0 ? this : this * (1 / l);
  }

  @override
  String toString() =>
      '(${x.toStringAsFixed(3)}, ${y.toStringAsFixed(3)}, ${z.toStringAsFixed(3)})';
}

class Mat3 {
  const Mat3(this.r0, this.r1, this.r2);

  factory Mat3.toAxes(Vec3 right, Vec3 up, Vec3 out) => Mat3(right, up, out);

  factory Mat3.rotation(Vec3 axis, double angle) {
    final a = axis.normalized;
    final c = math.cos(angle), s = math.sin(angle), t = 1 - c;
    return Mat3(
      Vec3(t * a.x * a.x + c, t * a.x * a.y - s * a.z, t * a.x * a.z + s * a.y),
      Vec3(t * a.x * a.y + s * a.z, t * a.y * a.y + c, t * a.y * a.z - s * a.x),
      Vec3(t * a.x * a.z - s * a.y, t * a.y * a.z + s * a.x, t * a.z * a.z + c),
    );
  }

  static const identity = Mat3(Vec3(1, 0, 0), Vec3(0, 1, 0), Vec3(0, 0, 1));

  final Vec3 r0;
  final Vec3 r1;
  final Vec3 r2;

  Vec3 apply(Vec3 v) => Vec3(r0.dot(v), r1.dot(v), r2.dot(v));

  Mat3 operator *(Mat3 o) {
    final c0 = Vec3(o.r0.x, o.r1.x, o.r2.x);
    final c1 = Vec3(o.r0.y, o.r1.y, o.r2.y);
    final c2 = Vec3(o.r0.z, o.r1.z, o.r2.z);
    Vec3 row(Vec3 r) => Vec3(r.dot(c0), r.dot(c1), r.dot(c2));
    return Mat3(row(r0), row(r1), row(r2));
  }
}

(Vec3 right, Vec3 up) faceAxes(Vec3 n, Vec3 hint) {
  var up = hint - n * hint.dot(n);
  if (up.length < 1e-6) {
    final other = n.x.abs() < 0.9 ? const Vec3(1, 0, 0) : const Vec3(0, 1, 0);
    up = other - n * other.dot(n);
  }
  up = up.normalized;
  return (up.cross(n).normalized, up);
}

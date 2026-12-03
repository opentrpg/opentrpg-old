import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'geometry.dart';

class ThrowFrame {
  const ThrowFrame(this.position, this.height, this.rotation);

  final Offset position;

  final double height;
  final Mat3 rotation;
}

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
  final spinAxis = Vec3(
    random.nextDouble() - 0.5,
    random.nextDouble() - 0.5,
    random.nextDouble() - 0.5,
  );
  final airSpin = 9 + 5 * random.nextDouble();

  final positions = <Offset>[];
  final heights = <double>[];
  final turns = <Mat3>[];
  var inside = false;
  for (var step = 0; step < fps * 4; step++) {
    positions.add(position);
    heights.add(height);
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
      climb = climb.abs() > 3 ? -climb * 0.38 : 0;
      velocity *= 0.82;
    }
    if (height == 0) {
      final slowed = math.max(0.0, moving - (260 + moving * 1.6) * dt);
      velocity = moving == 0 ? Offset.zero : velocity / moving * slowed;
    }
    position += velocity * dt;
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

  final rotations = List<Mat3>.filled(positions.length, resting);
  for (var i = positions.length - 2; i >= 0; i--) {
    rotations[i] = _transpose(turns[i]) * rotations[i + 1];
  }
  return [
    for (var i = 0; i < positions.length; i++) ThrowFrame(positions[i], heights[i], rotations[i]),
  ];
}

Mat3 _transpose(Mat3 m) =>
    Mat3(Vec3(m.r0.x, m.r1.x, m.r2.x), Vec3(m.r0.y, m.r1.y, m.r2.y), Vec3(m.r0.z, m.r1.z, m.r2.z));

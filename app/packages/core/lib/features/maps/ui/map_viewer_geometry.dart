import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../data/fog.dart';
import '../data/models.dart';

MapDetail mapAsPlayersSee(MapDetail map, FogMask? mask) => map.withPins([
  for (final pin in map.pins)
    if (!pin.visibility.isDmOnly && !(mask?.hides(pin.x, pin.y) ?? false)) pin,
]);

Size fitMapImage(Size viewport, double aspect) {
  if (viewport.width <= 0 || viewport.height <= 0) return Size.zero;
  final width = math.min(viewport.width, viewport.height * aspect);
  return Size(width, width / aspect);
}

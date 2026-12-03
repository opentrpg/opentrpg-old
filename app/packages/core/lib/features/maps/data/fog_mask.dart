import 'dart:math' as math;
import 'dart:typed_data';

import 'fog_png.dart';

class FogMask {
  FogMask._(this.width, this.height, this._pixels);

  factory FogMask.filled(int longSide, double aspectRatio, int value) {
    final aspect = aspectRatio.isFinite && aspectRatio > 0 ? aspectRatio : 1.0;
    final width = aspect >= 1 ? longSide : math.max(1, (longSide * aspect).round());
    final height = aspect >= 1 ? math.max(1, (longSide / aspect).round()) : longSide;
    return FogMask._(width, height, Uint8List(width * height)..fillRange(0, width * height, value));
  }

  static const hiddenThreshold = 140;

  static const revealed = 0;

  static const covered = 255;

  final int width;
  final int height;
  final Uint8List _pixels;

  Uint8List get pixels => _pixels;

  int at(int x, int y) => _pixels[y * width + x];

  FogMask copy() => FogMask._(width, height, Uint8List.fromList(_pixels));

  Uint8List snapshot() => Uint8List.fromList(_pixels);

  void restore(Uint8List snapshot) {
    if (snapshot.length == _pixels.length) _pixels.setAll(0, snapshot);
  }

  static const brushFeather = 2.5;

  void paintCircle(double cx, double cy, double radius, int value) {
    final r = math.max(radius, 0.5);
    final reveal = value < hiddenThreshold;
    final reach = r + brushFeather;
    final left = math.max(0, (cx - reach).floor());
    final right = math.min(width - 1, (cx + reach).ceil());
    final top = math.max(0, (cy - reach).floor());
    final bottom = math.min(height - 1, (cy + reach).ceil());
    const slope = covered / brushFeather;
    for (var y = top; y <= bottom; y++) {
      final dy = y + 0.5 - cy;
      for (var x = left; x <= right; x++) {
        final dx = x + 0.5 - cx;
        final d = math.sqrt(dx * dx + dy * dy);
        if (d > reach) continue;
        final i = y * width + x;
        final current = _pixels[i];
        if (reveal) {
          final ramp = (hiddenThreshold - 1 + (d - r) * slope).round().clamp(value, covered);
          if (ramp < current) _pixels[i] = ramp;
        } else {
          final ramp = (hiddenThreshold + (r - d) * slope).round().clamp(revealed, value);
          if (ramp > current) _pixels[i] = ramp;
        }
      }
    }
  }

  void fillRect(double left, double top, double right, double bottom, int value) {
    final x0 = left.floor().clamp(0, width);
    final x1 = right.ceil().clamp(0, width);
    final y0 = top.floor().clamp(0, height);
    final y1 = bottom.ceil().clamp(0, height);
    for (var y = y0; y < y1; y++) {
      _pixels.fillRange(y * width + x0, y * width + x1, value);
    }
  }

  void fill(int value) => _pixels.fillRange(0, _pixels.length, value);

  Uint8List encodePng() => encodeFogPng(width, height, _pixels);

  int coverageAt(double x, double y) =>
      at((x * width).floor().clamp(0, width - 1), (y * height).floor().clamp(0, height - 1));

  bool hides(double x, double y) => coverageAt(x, y) >= hiddenThreshold;

  static FogMask? tryDecode(Uint8List png) {
    final decoded = tryDecodeFogPng(png);
    return decoded == null ? null : FogMask._(decoded.width, decoded.height, decoded.pixels);
  }
}

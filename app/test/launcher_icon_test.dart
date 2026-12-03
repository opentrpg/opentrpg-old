import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  const res = 'android/app/src/main/res';
  const densities = {'mdpi': 1.0, 'hdpi': 1.5, 'xhdpi': 2.0, 'xxhdpi': 3.0, 'xxxhdpi': 4.0};

  img.Image load(String path) {
    final file = File(path);
    expect(file.existsSync(), isTrue, reason: path);
    return img.decodePng(file.readAsBytesSync())!;
  }

  double opaqueShare(img.Image image) {
    var opaque = 0;
    for (final p in image) {
      if (p.a > 10) opaque++;
    }
    return opaque / (image.width * image.height);
  }

  for (final MapEntry(key: density, value: scale) in densities.entries) {
    test('$density icon: layers with the d20 and at its size', () {
      final layer = (108 * scale).round();
      final background = load('$res/mipmap-$density/ic_launcher_background.png');
      final foreground = load('$res/mipmap-$density/ic_launcher_foreground.png');
      final monochrome = load('$res/mipmap-$density/ic_launcher_monochrome.png');
      final legacy = load('$res/mipmap-$density/ic_launcher.png');

      for (final image in [background, foreground, monochrome]) {
        expect(image.width, layer);
        expect(image.height, layer);
      }
      expect(legacy.width, (48 * scale).round());

      expect(opaqueShare(background), greaterThan(0.99));
      expect(opaqueShare(foreground), greaterThan(0.15));
      expect(foreground.getPixel(layer ~/ 2, layer ~/ 2).a, greaterThan(200));
      expect(opaqueShare(monochrome), greaterThan(0.05));
      expect(opaqueShare(legacy), greaterThan(0.85));
    });
  }
}

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

/// The Android launcher layers are rasterized from app/assets/brand/launcher/.
/// A bad rasterization once shipped the browser's "broken image" glyph (an
/// all-transparent square: a black icon on the phone), so this checks that
/// every layer really holds the d20.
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
    test('icono de $density: capas con el d20 y a su tamaño', () {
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

      // The background fills the whole layer.
      expect(opaqueShare(background), greaterThan(0.99));
      // The die covers a good part of the 66 dp safe zone, and its centre is drawn.
      expect(opaqueShare(foreground), greaterThan(0.15));
      expect(foreground.getPixel(layer ~/ 2, layer ~/ 2).a, greaterThan(200));
      // The monochrome layer is the outline of the die and its "T".
      expect(opaqueShare(monochrome), greaterThan(0.05));
      // The legacy icon is the full tile, rounded corners aside.
      expect(opaqueShare(legacy), greaterThan(0.85));
    });
  }
}

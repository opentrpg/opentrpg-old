import 'dart:io' show ZLibDecoder;
import 'dart:typed_data';

/// The fog of war of a map as downloaded: an 8-bit grayscale PNG stretched
/// over the whole image (0 = revealed, 255 = covered) and its ETag.
class MapFogImage {
  MapFogImage(this.png, {this.etag});

  final Uint8List png;
  final String? etag;

  /// The decoded mask, or null when the bytes are not a mask the app can
  /// read. Decoded on first use (only "Ver como jugadores" needs it).
  late final FogMask? mask = FogMask.tryDecode(png);
}

/// A decoded fog mask, one byte of coverage per pixel. Same format and same
/// threshold as the server (ADR 0011): grayscale, 8 bits, no interlacing.
class FogMask {
  FogMask._(this.width, this.height, this._pixels);

  /// Coverage from which a point is hidden from the players (inclusive).
  static const hiddenThreshold = 140;

  final int width;
  final int height;
  final Uint8List _pixels;

  int at(int x, int y) => _pixels[y * width + x];

  /// Coverage at a map-relative point (0..1, as pins are stored).
  int coverageAt(double x, double y) =>
      at((x * width).floor().clamp(0, width - 1), (y * height).floor().clamp(0, height - 1));

  /// Whether the players do not see what is at [x], [y].
  bool hides(double x, double y) => coverageAt(x, y) >= hiddenThreshold;

  static const _signature = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];

  /// Decodes [png]; null when it is not an 8-bit grayscale PNG without interlacing.
  static FogMask? tryDecode(Uint8List png) {
    try {
      return _decode(png);
    } on Object {
      return null;
    }
  }

  static FogMask? _decode(Uint8List png) {
    if (png.length < _signature.length) return null;
    for (var i = 0; i < _signature.length; i++) {
      if (png[i] != _signature[i]) return null;
    }
    final data = ByteData.sublistView(png);
    var offset = _signature.length;
    int? width, height;
    final idat = BytesBuilder(copy: false);
    var ended = false;
    while (offset + 12 <= png.length) {
      final length = data.getUint32(offset);
      if (offset + 12 + length > png.length) return null;
      final type = String.fromCharCodes(png, offset + 4, offset + 8);
      final body = Uint8List.sublistView(png, offset + 8, offset + 8 + length);
      offset += 12 + length;
      if (width == null) {
        if (type != 'IHDR' || length != 13) return null;
        final header = ByteData.sublistView(body);
        width = header.getUint32(0);
        height = header.getUint32(4);
        // Depth 8, color type 0, compression 0, filter 0, no interlacing.
        if (body[8] != 8 || body[9] != 0 || body[10] != 0 || body[11] != 0 || body[12] != 0) {
          return null;
        }
        if (width < 1 || height < 1 || width > 4096 || height > 4096) return null;
      } else if (type == 'IDAT') {
        idat.add(body);
      } else if (type == 'IEND') {
        ended = true;
        break;
      }
    }
    if (width == null || height == null || !ended) return null;

    final raw = ZLibDecoder().convert(idat.takeBytes());
    final stride = width + 1;
    if (raw.length < stride * height) return null;
    final pixels = Uint8List(width * height);
    for (var row = 0; row < height; row++) {
      final filter = raw[row * stride];
      final line = row * stride + 1;
      final current = row * width;
      final previous = (row - 1) * width;
      for (var i = 0; i < width; i++) {
        final left = i > 0 ? pixels[current + i - 1] : 0;
        final up = row > 0 ? pixels[previous + i] : 0;
        final upLeft = i > 0 && row > 0 ? pixels[previous + i - 1] : 0;
        final predictor = switch (filter) {
          0 => 0,
          1 => left,
          2 => up,
          3 => (left + up) >> 1,
          4 => _paeth(left, up, upLeft),
          _ => throw const FormatException('Unknown PNG filter'),
        };
        pixels[current + i] = (raw[line + i] + predictor) & 0xFF;
      }
    }
    return FogMask._(width, height, pixels);
  }

  static int _paeth(int a, int b, int c) {
    final p = a + b - c;
    final pa = (p - a).abs();
    final pb = (p - b).abs();
    final pc = (p - c).abs();
    if (pa <= pb && pa <= pc) return a;
    return pb <= pc ? b : c;
  }
}

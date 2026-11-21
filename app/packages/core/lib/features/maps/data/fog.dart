import 'dart:io' show ZLibDecoder, ZLibEncoder;
import 'dart:math' as math;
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
/// The fog brush of the desktop paints it in place and encodes it again.
class FogMask {
  FogMask._(this.width, this.height, this._pixels);

  /// A mask of [longSide] pixels on its longest side with the proportion
  /// [aspectRatio] (width over height, as the map), all at [value].
  factory FogMask.filled(int longSide, double aspectRatio, int value) {
    final aspect = aspectRatio.isFinite && aspectRatio > 0 ? aspectRatio : 1.0;
    final width = aspect >= 1 ? longSide : math.max(1, (longSide * aspect).round());
    final height = aspect >= 1 ? math.max(1, (longSide / aspect).round()) : longSide;
    return FogMask._(width, height, Uint8List(width * height)..fillRange(0, width * height, value));
  }

  /// Coverage from which a point is hidden from the players (inclusive).
  static const hiddenThreshold = 140;

  /// Coverage of a pixel the players see.
  static const revealed = 0;

  /// Coverage of a pixel nobody sees through.
  static const covered = 255;

  final int width;
  final int height;
  final Uint8List _pixels;

  /// The coverage of every pixel, row by row (read only by convention).
  Uint8List get pixels => _pixels;

  int at(int x, int y) => _pixels[y * width + x];

  /// An independent copy, to paint without touching this one.
  FogMask copy() => FogMask._(width, height, Uint8List.fromList(_pixels));

  /// The pixels as they are now, for [restore] (undo).
  Uint8List snapshot() => Uint8List.fromList(_pixels);

  /// Puts back a [snapshot] of this mask.
  void restore(Uint8List snapshot) {
    if (snapshot.length == _pixels.length) _pixels.setAll(0, snapshot);
  }

  /// Width in pixels of the soft edge of a [paintCircle] dab.
  static const brushFeather = 2.5;

  /// Paints a dab of [radius] pixels at [cx], [cy]: towards [value] inside,
  /// with a linear ramp of [brushFeather] pixels at the edge instead of a
  /// stair of whole pixels.
  ///
  /// Revealing ([value] below [hiddenThreshold]) only lowers the coverage
  /// (`min(current, ramp)`) and covering only raises it (`max`), so the same
  /// stroke twice gives the same mask. The ramp crosses [hiddenThreshold]
  /// exactly at [radius]: what hides a point is the same circle as the hard
  /// brush, and the centre stays at [value].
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
          // Just under the threshold at the radius, rising outwards.
          final ramp = (hiddenThreshold - 1 + (d - r) * slope).round().clamp(value, covered);
          if (ramp < current) _pixels[i] = ramp;
        } else {
          // At the threshold at the radius, falling outwards.
          final ramp = (hiddenThreshold + (r - d) * slope).round().clamp(revealed, value);
          if (ramp > current) _pixels[i] = ramp;
        }
      }
    }
  }

  /// The mask as the server takes it: an 8-bit grayscale PNG without
  /// interlacing (rows without filter, zlib).
  Uint8List encodePng() {
    final raw = Uint8List((width + 1) * height);
    for (var row = 0; row < height; row++) {
      raw.setRange(row * (width + 1) + 1, (row + 1) * (width + 1), _pixels, row * width);
    }
    final out = BytesBuilder(copy: false)..add(_signature);
    void chunk(String type, List<int> data) {
      final body = Uint8List(4 + data.length)
        ..setAll(0, type.codeUnits)
        ..setAll(4, data);
      out
        ..add(_u32(data.length))
        ..add(body)
        ..add(_u32(_crc32(body)));
    }

    chunk('IHDR', [..._u32(width), ..._u32(height), 8, 0, 0, 0, 0]);
    chunk('IDAT', ZLibEncoder(level: 6).convert(raw));
    chunk('IEND', const []);
    return out.takeBytes();
  }

  static List<int> _u32(int v) => [(v >> 24) & 0xFF, (v >> 16) & 0xFF, (v >> 8) & 0xFF, v & 0xFF];

  static final List<int> _crcTable = List.generate(256, (n) {
    var c = n;
    for (var k = 0; k < 8; k++) {
      c = (c & 1) != 0 ? 0xEDB88320 ^ (c >> 1) : c >> 1;
    }
    return c;
  });

  static int _crc32(List<int> bytes) {
    var crc = 0xFFFFFFFF;
    for (final b in bytes) {
      crc = _crcTable[(crc ^ b) & 0xFF] ^ (crc >> 8);
    }
    return crc ^ 0xFFFFFFFF;
  }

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

import 'dart:io' show ZLibDecoder, ZLibEncoder;
import 'dart:typed_data';

typedef FogPixels = ({int width, int height, Uint8List pixels});

const _signature = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];

Uint8List encodeFogPng(int width, int height, Uint8List pixels) {
  final raw = Uint8List((width + 1) * height);
  for (var row = 0; row < height; row++) {
    raw.setRange(row * (width + 1) + 1, (row + 1) * (width + 1), pixels, row * width);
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

FogPixels? tryDecodeFogPng(Uint8List png) {
  try {
    return _decode(png);
  } on Object {
    return null;
  }
}

List<int> _u32(int v) => [(v >> 24) & 0xFF, (v >> 16) & 0xFF, (v >> 8) & 0xFF, v & 0xFF];

final List<int> _crcTable = List.generate(256, (n) {
  var c = n;
  for (var k = 0; k < 8; k++) {
    c = (c & 1) != 0 ? 0xEDB88320 ^ (c >> 1) : c >> 1;
  }
  return c;
});

int _crc32(List<int> bytes) {
  var crc = 0xFFFFFFFF;
  for (final b in bytes) {
    crc = _crcTable[(crc ^ b) & 0xFF] ^ (crc >> 8);
  }
  return crc ^ 0xFFFFFFFF;
}

FogPixels? _decode(Uint8List png) {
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
  return (width: width, height: height, pixels: pixels);
}

int _paeth(int a, int b, int c) {
  final p = a + b - c;
  final pa = (p - a).abs();
  final pb = (p - b).abs();
  final pc = (p - c).abs();
  if (pa <= pb && pa <= pc) return a;
  return pb <= pc ? b : c;
}

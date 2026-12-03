import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:opentrpg_core/core/files/file_disk_cache.dart';

final Uint8List tinyPng = Uint8List.fromList(const [
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52, //
  0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, 0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
  0x89, 0x00, 0x00, 0x00, 0x0D, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0xF8, 0xFF, 0xFF, 0x3F,
  0x00, 0x05, 0xFE, 0x02, 0xFE, 0xA7, 0x35, 0x81, 0x84, 0x00, 0x00, 0x00, 0x00, 0x49, 0x45, 0x4E,
  0x44, 0xAE, 0x42, 0x60, 0x82,
]);

Override fakeImageLoaderOverride() =>
    fileBytesLoaderProvider.overrideWithValue((url) async => tinyPng);

Uint8List grayPng(int width, int height, int Function(int x, int y) gray, {int colorType = 0}) {
  final channels = colorType == 6 ? 4 : 1;
  final stride = width * channels;
  final rows = [
    for (var y = 0; y < height; y++)
      Uint8List.fromList([
        for (var x = 0; x < width; x++)
          for (var c = 0; c < channels; c++) colorType == 6 && c == 3 ? 255 : gray(x, y),
      ]),
  ];
  final raw = BytesBuilder();
  for (var y = 0; y < height; y++) {
    final filter = y % 5;
    raw.addByte(filter);
    final prev = y > 0 ? rows[y - 1] : Uint8List(stride);
    for (var i = 0; i < stride; i++) {
      final left = i >= channels ? rows[y][i - channels] : 0;
      final up = prev[i];
      final upLeft = i >= channels ? prev[i - channels] : 0;
      final p = left + up - upLeft;
      final paeth = (p - left).abs() <= (p - up).abs() && (p - left).abs() <= (p - upLeft).abs()
          ? left
          : (p - up).abs() <= (p - upLeft).abs()
          ? up
          : upLeft;
      final predictor = switch (filter) {
        1 => left,
        2 => up,
        3 => (left + up) >> 1,
        4 => paeth,
        _ => 0,
      };
      raw.addByte((rows[y][i] - predictor) & 0xFF);
    }
  }
  final out = BytesBuilder()..add(const [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
  void chunk(String type, List<int> data) {
    final body = [...type.codeUnits, ...data];
    out
      ..add(_u32(data.length))
      ..add(body)
      ..add(_u32(_crc32(body)));
  }

  chunk('IHDR', [..._u32(width), ..._u32(height), 8, colorType, 0, 0, 0]);
  chunk('IDAT', ZLibEncoder().convert(raw.takeBytes()));
  chunk('IEND', const []);
  return out.takeBytes();
}

List<int> _u32(int v) => [(v >> 24) & 0xFF, (v >> 16) & 0xFF, (v >> 8) & 0xFF, v & 0xFF];

int _crc32(List<int> bytes) {
  var crc = 0xFFFFFFFF;
  for (final b in bytes) {
    crc ^= b;
    for (var k = 0; k < 8; k++) {
      crc = (crc & 1) != 0 ? (crc >> 1) ^ 0xEDB88320 : crc >> 1;
    }
  }
  return crc ^ 0xFFFFFFFF;
}

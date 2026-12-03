import 'dart:typed_data';

import 'fog_mask.dart';

export 'fog_mask.dart';

class MapFogImage {
  MapFogImage(this.png, {this.etag});

  final Uint8List png;
  final String? etag;

  late final FogMask? mask = FogMask.tryDecode(png);
}

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/fog.dart';
import '../../data/maps_controllers.dart';
import '../../data/maps_repository.dart';
import '../../data/models.dart';
import 'fog_brush.dart';

class FogBrushKeeper {
  FogBrushKeeper({
    required this.ref,
    required this.isMounted,
    required this.onChange,
    required this.onConflict,
    required this.onError,
  });

  final WidgetRef ref;
  final bool Function() isMounted;
  final VoidCallback onChange;
  final VoidCallback onConflict;
  final VoidCallback onError;

  FogBrush? brush;
  ({MapFogImage? fog, int? version})? _loaded;

  FogBrush forMap(MapDetail map) {
    final current = brush;
    if (current != null && current.mapId == map.id) return current;
    if (current != null) _retire(current);
    final created = FogBrush(
      mapId: map.id,
      shape: current?.shape ?? FogShape.rectangle,
      aspectRatio: map.aspectRatio,
      repository: ref.read(mapsRepositoryProvider),
      onConflict: () {
        if (!isMounted()) return;
        ref.invalidate(mapDetailControllerProvider(map.id));
        onConflict();
      },
      onError: (_) => onError(),
      onSaved: (version) {
        if (isMounted()) {
          ref.read(mapDetailControllerProvider(map.id).notifier).setFogVersion(version);
        }
      },
    )..addListener(onChange);
    brush = created;
    _loaded = null;
    return created;
  }

  void sync(FogBrush target, MapFogImage? fog, int? version) {
    if (_loaded?.fog == fog && _loaded?.version == version) return;
    _loaded = (fog: fog, version: version);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (isMounted() && brush == target) target.load(fog, version);
    });
  }

  void dispose() {
    final current = brush;
    if (current != null) _retire(current);
  }

  void _retire(FogBrush retired) {
    retired.removeListener(onChange);
    unawaited(retired.save().whenComplete(retired.dispose));
  }
}

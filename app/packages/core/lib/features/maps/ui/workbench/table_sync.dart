import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/files/file_disk_cache.dart';
import '../../../../core/projector/table_projector.dart';
import '../../../../l10n/core_localizations.dart';
import '../../data/fog.dart';
import '../../data/maps_controllers.dart';
import '../../data/models.dart';
import '../map_viewer_geometry.dart';
import 'fog_brush.dart';
import 'stage_frame.dart';

typedef TableNotice = void Function(String Function(CoreLocalizations l10n) text, String key);

class TableSync {
  TableSync({
    required this.ref,
    required this.transform,
    required this.frame,
    required this.isMounted,
    required this.mapId,
    required this.brush,
    required this.lastFog,
    required this.notify,
  });

  final WidgetRef ref;
  final TransformationController transform;
  final StageFrame frame;
  final bool Function() isMounted;
  final String Function() mapId;
  final FogBrush? Function() brush;
  final MapFogImage? Function() lastFog;
  final TableNotice notify;

  String? _sentContent;
  Timer? _liveTimer;
  Timer? _viewTimer;

  void dispose() {
    _liveTimer?.cancel();
    _viewTimer?.cancel();
  }

  Rect viewRect() {
    final image = frame.image;
    final viewport = frame.viewport;
    if (image.isEmpty) return const Rect.fromLTWH(0, 0, 1, 1);
    final topLeft = transform.toScene(Offset.zero);
    final bottomRight = transform.toScene(Offset(viewport.width, viewport.height));
    final dx = (viewport.width - image.width) / 2;
    final dy = (viewport.height - image.height) / 2;
    double x(double v) => ((v - dx) / image.width).clamp(0.0, 1.0);
    double y(double v) => ((v - dy) / image.height).clamp(0.0, 1.0);
    return Rect.fromLTRB(x(topLeft.dx), y(topLeft.dy), x(bottomRight.dx), y(bottomRight.dy));
  }

  bool framedAsTable(TableScene scene) {
    final view = viewRect();
    const tolerance = 0.002;
    return (view.left - scene.view.left).abs() < tolerance &&
        (view.top - scene.view.top).abs() < tolerance &&
        (view.right - scene.view.right).abs() < tolerance &&
        (view.bottom - scene.view.bottom).abs() < tolerance;
  }

  Future<void> run(Future<void> Function(TableProjectorController table) action) async {
    try {
      await action(ref.read(tableProjectorProvider.notifier));
    } catch (_) {
      notify((l10n) => l10n.mapsTableWindowError, 'table-error');
    }
  }

  void followFraming() {
    if (_viewTimer?.isActive ?? false) return;
    _viewTimer = Timer(const Duration(milliseconds: 40), () {
      if (!isMounted()) return;
      final live = ref.read(tableProjectorProvider).live;
      if (live == null || live.mapId != mapId()) return;
      unawaited(run((table) => table.reframe(mapId(), viewRect())));
    });
  }

  FogMask? _tableMask(MapDetail map, FogBrush brush) =>
      brush.mask ??
      lastFog()?.mask ??
      (map.hasFog ? FogMask.filled(FogBrush.newMaskSide, map.aspectRatio, FogMask.covered) : null);

  List<TableScenePin> _pins(MapDetail map, FogMask? mask) => [
    for (final pin in mapAsPlayersSee(map, mask).pins)
      TableScenePin(
        x: pin.x,
        y: pin.y,
        title: pin.title,
        icon: pin.icon.apiValue,
        color: pin.color,
        labelOffsetX: pin.labelOffsetX,
        labelOffsetY: pin.labelOffsetY,
      ),
  ];

  String _signature(MapDetail map, FogBrush brush, FogMask? mask) {
    String f(double v) => v.toStringAsFixed(3);
    final pins = _pins(map, mask)
        .map(
          (p) =>
              '${f(p.x)},${f(p.y)},${p.title},${p.icon},${p.color},'
              '${p.labelOffsetX},${p.labelOffsetY}',
        )
        .join(';');
    return [map.id, map.fogVersion, brush.edits, pins].join('|');
  }

  void followLive(MapDetail map, FogBrush brush, FogMask? mask) {
    final content = _signature(map, brush, mask);
    if (content == _sentContent || (_liveTimer?.isActive ?? false)) return;
    _liveTimer = Timer(const Duration(milliseconds: 250), () async {
      final live = ref.read(tableProjectorProvider).live;
      final current = this.brush();
      final detail = ref.read(mapDetailControllerProvider(mapId())).value;
      if (!isMounted() ||
          live == null ||
          current == null ||
          detail == null ||
          detail.id != live.mapId) {
        return;
      }
      final nowMask = _tableMask(detail, current);
      final signature = _signature(detail, current, nowMask);
      _sentContent = signature;
      await run(
        (table) => table.refresh(
          live.withContent(
            fog: current.mask?.encodePng() ?? lastFog()?.png ?? nowMask?.encodePng(),
            pins: _pins(detail, nowMask),
            signature: signature,
          ),
        ),
      );
    });
  }

  Future<void> bring(MapDetail map, FogBrush brush) async {
    final mask = _tableMask(map, brush);
    final signature = _signature(map, brush, mask);
    final view = viewRect();
    final pins = _pins(map, mask);
    final fog = brush.mask?.encodePng() ?? lastFog()?.png ?? mask?.encodePng();
    try {
      final image = await ref.read(fileBytesLoaderProvider)(map.url);
      await ref
          .read(tableProjectorProvider.notifier)
          .bringToTable(
            TableScene(
              mapId: map.id,
              mapName: map.name,
              aspectRatio: map.aspectRatio,
              image: image,
              fog: fog,
              view: view,
              pins: pins,
              signature: signature,
            ),
          );
      _sentContent = signature;
      notify((l10n) => l10n.mapsTableBrought(map.name), 'table-brought');
    } catch (_) {
      notify((l10n) => l10n.mapsTableBringError, 'table-error');
    }
  }
}

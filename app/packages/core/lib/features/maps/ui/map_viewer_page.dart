import 'dart:math' as math;

import 'dart:async';

import 'package:flutter/gestures.dart' show kPrimaryButton;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/cache/stale_data.dart';
import '../../../core/network/connectivity.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_icon.dart';
import '../../../core/theme/icons.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_message.dart';
import '../../../core/ui/adaptive_scaffold.dart';
import '../../../core/ui/content_widgets.dart';
import '../../../core/ui/offline_widgets.dart';
import '../../campaigns/data/campaigns_controller.dart';
import '../../lore/data/lore_controllers.dart';
import '../data/fog.dart';
import '../data/maps_controllers.dart';
import '../data/maps_repository.dart';
import '../data/models.dart';
import 'map_canvas.dart';
import 'map_pin_actions.dart';
import 'workbench/fog_brush.dart';
import 'workbench/map_workbench.dart';

export 'map_canvas.dart' show FogLayer;

/// A map image with zoom and pan and its pins, placed by relative x and y so
/// they follow the rendered size, with their labels where the DM placed them.
/// Tapping a pin opens a sheet with its note, lore link and the map it leads
/// to. The fog of war covers the image: opaque for the players, see-through
/// for the DM, who can switch to what the players see. DMs add pins (long
/// press, or the app bar button at the centre of the view), drag them to move
/// them, and edit or delete them.
///
/// "Niebla" (DM only, beside "Ver como jugadores") opens the brush of the map
/// table right here: Cubrir or Revelar, the size of the brush and Deshacer
/// ([FogBrush]). The fog is saved on the server as on the table (`PUT /fog`);
/// the players see it covered and cannot clear it.
///
/// For a DM with a window of 1200 dp or more (the desktop), the map takes the
/// whole window with its tools in floating islands ([MapWorkbench]).
class MapViewerPage extends ConsumerStatefulWidget {
  const MapViewerPage({super.key, required this.campaignId, required this.mapId});

  final String campaignId;
  final String mapId;

  @override
  ConsumerState<MapViewerPage> createState() => _MapViewerPageState();
}

class _MapViewerPageState extends ConsumerState<MapViewerPage> {
  final _transform = TransformationController();

  /// Pin being dragged and its current relative position.
  String? _draggingId;
  Offset _dragPosition = Offset.zero;

  /// The DM previews the map as the players get it: opaque fog, no DM-only
  /// pins and no pins under the fog.
  bool _viewAsPlayers = false;

  /// Last fog drawn, kept while a newer revision is fetched.
  MapFogImage? _lastFog;

  /// The DM paints the fog ("Niebla"), with [_fogTool].
  bool _painting = false;
  MapTool _fogTool = MapTool.cover;
  FogBrush? _brush;
  ({MapFogImage? fog, int? version})? _loaded;

  /// The last point of the stroke, in the coordinates of the image, and the
  /// fingers on the map: a second one (a pinch) ends the stroke.
  Offset? _lastDab;
  final Set<int> _pointers = {};
  Size _image = Size.zero;

  @override
  void dispose() {
    _transform.dispose();
    final brush = _brush;
    if (brush != null) {
      brush.removeListener(_onBrush);
      unawaited(brush.save().whenComplete(brush.dispose));
    }
    super.dispose();
  }

  void _onBrush() {
    if (mounted) setState(() {});
  }

  FogBrush _brushFor(MapDetail map) {
    final current = _brush;
    if (current != null && current.mapId == map.id) return current;
    final brush = FogBrush(
      mapId: map.id,
      aspectRatio: map.aspectRatio,
      repository: ref.read(mapsRepositoryProvider),
      onConflict: () {
        if (!mounted) return;
        ref.invalidate(mapDetailControllerProvider(map.id));
        showAppMessage(
          context,
          'Otra persona cambió la niebla de este mapa: se cargó la suya.',
          key: const Key('fog-conflict'),
        );
      },
      onError: (_) {
        if (mounted) {
          showAppMessage(
            context,
            'No se pudo guardar la niebla. Se volverá a intentar con el próximo trazo.',
            key: const Key('fog-error'),
          );
        }
      },
      onSaved: (version) {
        if (mounted) ref.read(mapDetailControllerProvider(map.id).notifier).setFogVersion(version);
      },
    )..addListener(_onBrush);
    _brush = brush;
    _loaded = null;
    return brush;
  }

  void _togglePainting() {
    setState(() {
      _painting = !_painting;
      _draggingId = null;
      _lastDab = null;
      if (_painting) _viewAsPlayers = false;
    });
    // Leaving the brush sends what is left at once.
    if (!_painting) unawaited(_brush?.save());
  }

  double get _scale => _transform.value.getMaxScaleOnAxis();

  void _strokeStart(FogBrush brush, PointerDownEvent event) {
    _pointers.add(event.pointer);
    if (_pointers.length > 1) {
      _strokeEnd(brush);
      return;
    }
    if (event.buttons & kPrimaryButton == 0 || _image.isEmpty) return;
    brush.beginStroke(_fogTool);
    _lastDab = event.localPosition;
    brush.paintSegment(
      from: event.localPosition,
      to: event.localPosition,
      image: _image,
      scale: _scale,
      tool: _fogTool,
    );
  }

  void _strokeMove(FogBrush brush, PointerMoveEvent event) {
    final from = _lastDab;
    if (from == null || _pointers.length > 1) return;
    brush.paintSegment(
      from: from,
      to: event.localPosition,
      image: _image,
      scale: _scale,
      tool: _fogTool,
    );
    _lastDab = event.localPosition;
  }

  void _strokeEnd(FogBrush brush, [PointerEvent? event]) {
    if (event != null) _pointers.remove(event.pointer);
    if (_lastDab == null) return;
    _lastDab = null;
    brush.endStroke();
  }

  MapPinActions get _pins =>
      MapPinActions(context: context, ref: ref, campaignId: widget.campaignId, mapId: widget.mapId);

  Future<void> _endDrag(MapPin pin) async {
    final target = _dragPosition;
    setState(() => _draggingId = null);
    await _pins.move(pin, target);
  }

  @override
  Widget build(BuildContext context) {
    final isDmRole =
        ref.watch(campaignDetailControllerProvider(widget.campaignId)).value?.myRole.isAtLeastDm ??
        false;
    // The desktop table of the DM: the whole window, unless the map is the
    // detail beside the list of maps.
    if (isDmRole &&
        AdaptiveBreakpoints.usesTwoPanes(context) &&
        ListDetailScope.maybeOf(context) == null) {
      return MapWorkbench(campaignId: widget.campaignId, initialMapId: widget.mapId);
    }
    final map = ref.watch(mapDetailControllerProvider(widget.mapId));
    // A DM previewing the players' view gets their view: no editing either.
    final isDm = isDmRole && !_viewAsPlayers;
    // Loaded here so `[[slug]]` links in notes resolve and the pin form can list entries.
    ref.watch(loreControllerProvider(widget.campaignId));
    // The pin form offers the other maps as link targets.
    if (isDmRole) ref.watch(mapsControllerProvider(widget.campaignId));
    final fogVersion = map.value?.fogVersion;
    // While a new revision loads, the previous mask stays: the map is never
    // shown uncovered in between.
    final fog = fogVersion == null
        ? null
        : ref.watch(mapFogProvider((mapId: widget.mapId, version: fogVersion))).value ?? _lastFog;
    _lastFog = fog;
    final loaded = map.value;
    final brush = isDmRole && loaded != null && (_painting || _brush != null)
        ? _brushFor(loaded)
        : null;
    if (brush != null && (_loaded?.fog != fog || _loaded?.version != fogVersion)) {
      _loaded = (fog: fog, version: fogVersion);
      // After the frame: loading notifies the listeners of the brush.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _brush == brush) brush.load(fog, fogVersion);
      });
    }
    final canWrite = ref.watch(canWriteProvider);
    final painting = isDm && _painting && brush != null && canWrite;

    return Scaffold(
      appBar: AppBar(
        title: Text(map.value?.name ?? 'Mapa'),
        actions: [
          // Beside the list (two panes), the map can take the whole window.
          if (ListDetailScope.maybeOf(context) != null)
            IconButton(
              key: const Key('map-full-screen'),
              tooltip: 'Pantalla completa',
              icon: const Icon(Icons.fullscreen),
              onPressed: () => context.push(AppRoutes.map(widget.campaignId, widget.mapId)),
            ),
          if (isDmRole)
            Tooltip(
              message: _painting ? 'Terminar con la niebla' : 'Cubrir o revelar partes del mapa',
              child: TextButton.icon(
                key: const Key('map-fog-mode'),
                onPressed: canWrite || _painting ? _togglePainting : null,
                style: _painting
                    ? TextButton.styleFrom(
                        backgroundColor: context.tokens.arcane.withValues(alpha: 0.2),
                      )
                    : null,
                icon: const AppIcon(AppIcons.fog, size: 20),
                label: const Text('Niebla'),
              ),
            ),
          if (isDmRole)
            IconButton(
              key: const Key('map-view-as-players'),
              isSelected: _viewAsPlayers,
              tooltip: _viewAsPlayers ? 'Ver como DM' : 'Ver como jugadores',
              icon: const Icon(Icons.groups_outlined),
              selectedIcon: const Icon(Icons.groups),
              onPressed: () {
                if (_painting) _togglePainting();
                setState(() {
                  _viewAsPlayers = !_viewAsPlayers;
                  _draggingId = null;
                });
              },
            ),
        ],
      ),
      body: OfflineBannerLayout(
        scopes: [staleTree(MapsRepository.mapPath(widget.mapId))],
        child: map.when(
          skipLoadingOnReload: true,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => ContentErrorView(
            error: error,
            onRetry: () => ref.invalidate(mapDetailControllerProvider(widget.mapId)),
          ),
          data: (map) => LayoutBuilder(
            builder: (context, constraints) {
              final viewport = constraints.biggest;
              final image = fitMapImage(viewport, map.aspectRatio);
              _image = image;
              final mask = brush?.mask;
              return Stack(
                children: [
                  InteractiveViewer(
                    transformationController: _transform,
                    minScale: 1,
                    maxScale: 8,
                    // While painting one finger paints; two still zoom.
                    panEnabled: _draggingId == null && !painting,
                    scaleEnabled: _draggingId == null,
                    child: SizedBox(
                      width: viewport.width,
                      height: viewport.height,
                      child: Center(
                        child: Listener(
                          onPointerDown: painting ? (event) => _strokeStart(brush, event) : null,
                          onPointerMove: painting ? (event) => _strokeMove(brush, event) : null,
                          onPointerUp: painting ? (event) => _strokeEnd(brush, event) : null,
                          onPointerCancel: painting ? (event) => _strokeEnd(brush, event) : null,
                          child: MapCanvas(
                            map: _viewAsPlayers ? mapAsPlayersSee(map, mask ?? fog?.mask) : map,
                            size: image,
                            isDm: isDm,
                            fog: fog,
                            fogOverlay: brush == null || mask == null || !isDm
                                ? null
                                : FogMaskLayer(
                                    mask: mask,
                                    revision: brush.edits,
                                    opacity: dmFogOpacity,
                                  ),
                            fogOpacity: isDm ? dmFogOpacity : 1,
                            transform: _transform,
                            draggingId: _draggingId,
                            dragPosition: _dragPosition,
                            pinsInteractive: !painting,
                            onLongPress: painting ? null : (x, y) => _pins.add(x, y),
                            onTapPin: (pin) => _pins.show(pin, isDm: isDm),
                            onDragStart: painting
                                ? null
                                : (pin) => setState(() {
                                    _draggingId = pin.id;
                                    _dragPosition = Offset(pin.x, pin.y);
                                  }),
                            onDragUpdate: (delta) => setState(() {
                              _dragPosition = Offset(
                                (_dragPosition.dx + delta.dx / image.width).clamp(0.0, 1.0),
                                (_dragPosition.dy + delta.dy / image.height).clamp(0.0, 1.0),
                              );
                            }),
                            onDragEnd: _endDrag,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (painting)
                    Positioned(
                      left: 16,
                      right: 16,
                      bottom: 16,
                      child: Center(
                        child: _FogBar(
                          brush: brush,
                          tool: _fogTool,
                          onTool: (tool) => setState(() => _fogTool = tool),
                          onDone: _togglePainting,
                        ),
                      ),
                    )
                  else if (isDm)
                    Positioned(
                      right: 16,
                      bottom: 16,
                      child: OfflineAwareFab(
                        fabKey: const Key('map-add-pin'),
                        onPressed: () {
                          final center = _transform.toScene(
                            Offset(viewport.width / 2, viewport.height / 2),
                          );
                          final x = (center.dx - (viewport.width - image.width) / 2) / image.width;
                          final y =
                              (center.dy - (viewport.height - image.height) / 2) / image.height;
                          _pins.add(x.clamp(0.0, 1.0), y.clamp(0.0, 1.0));
                        },
                        icon: const Icon(Icons.add_location_alt_outlined),
                        label: const Text('Añadir pin'),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// [map] with only the pins the server would send to a player.
MapDetail mapAsPlayersSee(MapDetail map, FogMask? mask) => map.withPins([
  for (final pin in map.pins)
    if (!pin.visibility.isDmOnly && !(mask?.hides(pin.x, pin.y) ?? false)) pin,
]);

/// Largest size with [aspect] that fits in [viewport].
Size fitMapImage(Size viewport, double aspect) {
  if (viewport.width <= 0 || viewport.height <= 0) return Size.zero;
  final width = math.min(viewport.width, viewport.height * aspect);
  return Size(width, width / aspect);
}

/// The brush of "Niebla" on the map page: Cubrir or Revelar, the size of the
/// brush, Deshacer and "Listo", with what the save is doing.
class _FogBar extends StatelessWidget {
  const _FogBar({
    required this.brush,
    required this.tool,
    required this.onTool,
    required this.onDone,
  });

  final FogBrush brush;
  final MapTool tool;
  final ValueChanged<MapTool> onTool;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final status = switch (brush.status) {
      FogSaveStatus.pending => 'Cambios sin guardar',
      FogSaveStatus.saving => 'Guardando…',
      FogSaveStatus.saved => 'Niebla guardada',
      FogSaveStatus.idle => null,
    };
    return Material(
      key: const Key('map-fog-bar'),
      color: tokens.stoneRaised.withValues(alpha: 0.94),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: tokens.rune.withValues(alpha: 0.8)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8),
        // On a phone the bar wraps onto a second line instead of hiding "Listo".
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 4,
          runSpacing: 4,
          children: [
            SegmentedButton<MapTool>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                  value: MapTool.cover,
                  icon: AppIcon(AppIcons.fog),
                  label: Text('Cubrir', key: Key('map-fog-cover')),
                ),
                ButtonSegment(
                  value: MapTool.reveal,
                  icon: AppIcon(AppIcons.eye),
                  label: Text('Revelar', key: Key('map-fog-reveal')),
                ),
              ],
              selected: {tool},
              onSelectionChanged: (selection) => onTool(selection.first),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  key: const Key('map-fog-smaller'),
                  tooltip: 'Pincel más pequeño',
                  onPressed: brush.shrink,
                  icon: const Icon(Icons.remove),
                ),
                Text(
                  '${brush.size.round()} px',
                  key: const Key('map-fog-size'),
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                IconButton(
                  key: const Key('map-fog-bigger'),
                  tooltip: 'Pincel más grande',
                  onPressed: brush.grow,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            TextButton.icon(
              key: const Key('map-fog-undo'),
              onPressed: brush.canUndo ? brush.undo : null,
              icon: const AppIcon(AppIcons.undo),
              label: const Text('Deshacer'),
            ),
            if (status != null)
              Text(
                status,
                key: const Key('map-fog-status'),
                style: theme.textTheme.bodySmall?.copyWith(color: tokens.boneMuted),
              ),
            FilledButton(
              key: const Key('map-fog-done'),
              onPressed: onDone,
              child: const Text('Listo'),
            ),
          ],
        ),
      ),
    );
  }
}

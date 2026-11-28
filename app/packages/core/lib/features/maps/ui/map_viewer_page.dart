import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/cache/stale_data.dart';
import '../../../core/router/app_router.dart';
import '../../../core/ui/adaptive_scaffold.dart';
import '../../../core/ui/content_widgets.dart';
import '../../../core/ui/offline_widgets.dart';
import '../../campaigns/data/campaigns_controller.dart';
import '../../lore/data/lore_controllers.dart';
import '../../desktop/data/desktop_workspace.dart';
import '../data/fog.dart';
import '../data/maps_controllers.dart';
import '../data/maps_repository.dart';
import '../data/models.dart';
import 'map_canvas.dart';
import 'map_pin_actions.dart';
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

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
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
    // The desktop table of the DM: the whole window (always on a computer),
    // unless the map is the detail beside the list of maps.
    if (isDmRole &&
        (ref.watch(desktopUiProvider) || AdaptiveBreakpoints.usesTwoPanes(context)) &&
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
            IconButton(
              key: const Key('map-view-as-players'),
              isSelected: _viewAsPlayers,
              tooltip: _viewAsPlayers ? 'Ver como DM' : 'Ver como jugadores',
              icon: const Icon(Icons.groups_outlined),
              selectedIcon: const Icon(Icons.groups),
              onPressed: () => setState(() {
                _viewAsPlayers = !_viewAsPlayers;
                _draggingId = null;
              }),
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
              return Stack(
                children: [
                  InteractiveViewer(
                    transformationController: _transform,
                    minScale: 1,
                    maxScale: 8,
                    panEnabled: _draggingId == null,
                    scaleEnabled: _draggingId == null,
                    child: SizedBox(
                      width: viewport.width,
                      height: viewport.height,
                      child: Center(
                        child: MapCanvas(
                          map: _viewAsPlayers ? mapAsPlayersSee(map, fog?.mask) : map,
                          size: image,
                          isDm: isDm,
                          fog: fog,
                          fogOpacity: isDm ? dmFogOpacity : 1,
                          transform: _transform,
                          draggingId: _draggingId,
                          dragPosition: _dragPosition,
                          onLongPress: (x, y) => _pins.add(x, y),
                          onTapPin: (pin) => _pins.show(pin, isDm: isDm),
                          onDragStart: (pin) => setState(() {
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
                  if (isDm)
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

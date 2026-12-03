import '../../../core/systems/system_terms_ref.dart';

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/cache/stale_data.dart';
import '../../../core/network/connectivity.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_icon.dart';
import '../../../core/theme/icons.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/adaptive_scaffold.dart';
import '../../../core/ui/app_message.dart';
import '../../../core/ui/content_widgets.dart';
import '../../../core/ui/offline_widgets.dart';
import '../../../l10n/core_l10n.dart';
import '../../campaigns/data/campaigns_controller.dart';
import '../../lore/data/lore_controllers.dart';
import '../data/fog.dart';
import '../data/maps_controllers.dart';
import '../data/maps_repository.dart';
import 'map_viewer_body.dart';
import 'workbench/fog_brush.dart';
import 'workbench/fog_brush_keeper.dart';
import 'workbench/map_workbench.dart';

export 'map_canvas.dart' show FogLayer;
export 'map_viewer_geometry.dart';

class MapViewerPage extends ConsumerStatefulWidget {
  const MapViewerPage({super.key, required this.campaignId, required this.mapId});

  final String campaignId;
  final String mapId;

  @override
  ConsumerState<MapViewerPage> createState() => _MapViewerPageState();
}

class _MapViewerPageState extends ConsumerState<MapViewerPage> {
  final _transform = TransformationController();
  late final _keeper = FogBrushKeeper(
    ref: ref,
    isMounted: () => mounted,
    onChange: () {
      if (mounted) setState(() {});
    },
    onConflict: () => _message(context.l10n.mapsViewerFogConflict, 'fog-conflict'),
    onError: () => _message(context.l10n.mapsFogSaveError, 'fog-error'),
  );
  bool _viewAsPlayers = false;
  MapFogImage? _lastFog;
  bool _painting = false;
  MapTool _fogTool = MapTool.cover;

  @override
  void dispose() {
    _transform.dispose();
    _keeper.dispose();
    super.dispose();
  }

  void _message(String text, String key) {
    if (mounted) showAppMessage(context, text, key: Key(key));
  }

  void _togglePainting() {
    setState(() {
      _painting = !_painting;
      if (_painting) _viewAsPlayers = false;
    });
    if (!_painting) unawaited(_keeper.brush?.save());
  }

  void _toggleViewAsPlayers() {
    if (_painting) _togglePainting();
    setState(() => _viewAsPlayers = !_viewAsPlayers);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDmRole =
        ref.watch(campaignDetailControllerProvider(widget.campaignId)).value?.myRole.isAtLeastDm ??
        false;
    if (isDmRole &&
        AdaptiveBreakpoints.usesTwoPanes(context) &&
        ListDetailScope.maybeOf(context) == null) {
      return MapWorkbench(campaignId: widget.campaignId, initialMapId: widget.mapId);
    }
    final map = ref.watch(mapDetailControllerProvider(widget.mapId));
    final isDm = isDmRole && !_viewAsPlayers;
    ref.watch(loreControllerProvider(widget.campaignId));
    if (isDmRole) ref.watch(mapsControllerProvider(widget.campaignId));
    final fogVersion = map.value?.fogVersion;
    final fog = fogVersion == null
        ? null
        : ref.watch(mapFogProvider((mapId: widget.mapId, version: fogVersion))).value ?? _lastFog;
    _lastFog = fog;
    final loaded = map.value;
    final brush = isDmRole && loaded != null && (_painting || _keeper.brush != null)
        ? _keeper.forMap(loaded)
        : null;
    if (brush != null) _keeper.sync(brush, fog, fogVersion);
    final canWrite = ref.watch(canWriteProvider);
    final painting = isDm && _painting && brush != null && canWrite;

    return Scaffold(
      appBar: AppBar(
        title: Text(map.value?.name ?? l10n.mapsViewerTitle),
        actions: [
          if (ListDetailScope.maybeOf(context) != null)
            IconButton(
              key: const Key('map-full-screen'),
              tooltip: l10n.mapsViewerFullScreen,
              icon: const Icon(Icons.fullscreen),
              onPressed: () => context.push(AppRoutes.map(widget.campaignId, widget.mapId)),
            ),
          if (isDmRole) ...[
            Tooltip(
              message: _painting ? l10n.mapsViewerFogEnd : l10n.mapsViewerFogStart,
              child: TextButton.icon(
                key: const Key('map-fog-mode'),
                onPressed: canWrite || _painting ? _togglePainting : null,
                style: _painting
                    ? TextButton.styleFrom(
                        backgroundColor: context.tokens.arcane.withValues(alpha: 0.2),
                      )
                    : null,
                icon: const AppIcon(AppIcons.fog, size: 20),
                label: Text(l10n.mapsViewerFog),
              ),
            ),
            IconButton(
              key: const Key('map-view-as-players'),
              isSelected: _viewAsPlayers,
              tooltip: _viewAsPlayers
                  ? l10n.mapsViewerViewAsDm(ref.watchGm(context, widget.campaignId))
                  : l10n.mapsViewerViewAsPlayers,
              icon: const Icon(Icons.groups_outlined),
              selectedIcon: const Icon(Icons.groups),
              onPressed: _toggleViewAsPlayers,
            ),
          ],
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
          data: (map) => MapViewerBody(
            map: map,
            campaignId: widget.campaignId,
            transform: _transform,
            brush: brush,
            fog: fog,
            isDm: isDm,
            viewAsPlayers: _viewAsPlayers,
            painting: painting,
            fogTool: _fogTool,
            onFogTool: (tool) => setState(() => _fogTool = tool),
            onDone: _togglePainting,
          ),
        ),
      ),
    );
  }
}

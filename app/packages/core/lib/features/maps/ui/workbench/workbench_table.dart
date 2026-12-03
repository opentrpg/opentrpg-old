import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/projector/table_projector.dart';
import '../../../../core/ui/content_widgets.dart';
import '../../data/fog.dart';
import '../../data/maps_controllers.dart';
import '../../data/models.dart';
import '../../domain/map_tree.dart';
import 'fog_brush.dart';
import 'live_indicator.dart';
import 'stage_frame.dart';
import 'table_sync.dart';
import 'workbench_islands.dart';
import 'workbench_stage.dart';

class WorkbenchTable extends ConsumerWidget {
  const WorkbenchTable({
    super.key,
    required this.stackKey,
    required this.campaignId,
    required this.mapId,
    required this.mapState,
    required this.fog,
    required this.maps,
    required this.tree,
    required this.brush,
    required this.sync,
    required this.tool,
    required this.canWrite,
    required this.viewAsPlayers,
    required this.hasTable,
    required this.projector,
    required this.live,
    required this.framed,
    required this.transform,
    required this.frame,
    required this.keys,
    required this.onTool,
    required this.onViewAsPlayers,
    required this.onOpenMap,
  });

  static const _compactWidth = 680.0;
  static const _liveBadgeWidth = 840.0;

  final GlobalKey stackKey;
  final String campaignId;
  final String mapId;
  final AsyncValue<MapDetail> mapState;
  final MapFogImage? fog;
  final List<MapSummary> maps;
  final MapTree tree;
  final FogBrush? brush;
  final TableSync sync;
  final MapTool tool;
  final bool canWrite;
  final bool viewAsPlayers;
  final bool hasTable;
  final TableProjectorState projector;
  final bool live;
  final bool framed;
  final TransformationController transform;
  final StageFrame frame;
  final FocusNode keys;
  final ValueChanged<MapTool> onTool;
  final VoidCallback onViewAsPlayers;
  final ValueChanged<String> onOpenMap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loaded = mapState.value;
    final map = loaded?.id == mapId ? loaded : null;
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < _compactWidth;
        return Stack(
          key: stackKey,
          children: [
            Positioned.fill(
              child: mapState.hasError && map == null
                  ? ContentErrorView(
                      error: mapState.error!,
                      onRetry: () => ref.invalidate(mapDetailControllerProvider(mapId)),
                    )
                  : map == null || brush == null
                  ? const Center(child: CircularProgressIndicator())
                  : WorkbenchStage(
                      map: map,
                      brush: brush!,
                      fog: fog,
                      canWrite: canWrite,
                      tool: tool,
                      viewAsPlayers: viewAsPlayers,
                      campaignId: campaignId,
                      transform: transform,
                      frame: frame,
                      keys: keys,
                      onOpenMap: onOpenMap,
                    ),
            ),
            if (live) ...liveIndicator(context, showBadge: constraints.maxWidth >= _liveBadgeWidth),
            Positioned.fill(
              child: WorkbenchIslands(
                key: const Key('workbench-islands'),
                stackKey: stackKey,
                campaignId: campaignId,
                mapId: mapId,
                map: map,
                maps: maps,
                tree: tree,
                brush: brush,
                sync: sync,
                tool: tool,
                canWrite: canWrite,
                viewAsPlayers: viewAsPlayers,
                hasTable: hasTable,
                projector: projector,
                live: live,
                framed: framed,
                compact: compact,
                width: compact ? ((constraints.maxWidth - 48) / 2).clamp(180.0, 300.0) : 300.0,
                onTool: onTool,
                onViewAsPlayers: onViewAsPlayers,
                onOpenMap: onOpenMap,
              ),
            ),
          ],
        );
      },
    );
  }
}

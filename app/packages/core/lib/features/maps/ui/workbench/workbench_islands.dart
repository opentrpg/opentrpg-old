import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/projector/table_projector.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_icon.dart';
import '../../../../core/theme/icons.dart';
import '../../../../l10n/core_l10n.dart';
import '../../../desktop/data/desktop_workspace.dart';
import '../../data/models.dart';
import '../../domain/map_tree.dart';
import 'fog_brush.dart';
import 'islands_reporter.dart';
import 'maps_island.dart';
import 'parent_picker.dart';
import 'table_islands.dart';
import 'table_shortcuts.dart';
import 'table_status_island.dart';
import 'table_sync.dart';
import 'tools_island.dart';

class WorkbenchIslands extends ConsumerStatefulWidget {
  const WorkbenchIslands({
    super.key,
    required this.stackKey,
    required this.campaignId,
    required this.mapId,
    required this.map,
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
    required this.compact,
    required this.width,
    required this.onTool,
    required this.onViewAsPlayers,
    required this.onOpenMap,
  });

  final GlobalKey stackKey;
  final String campaignId;
  final String mapId;
  final MapDetail? map;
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
  final bool compact;
  final double width;
  final ValueChanged<MapTool> onTool;
  final VoidCallback onViewAsPlayers;
  final ValueChanged<String> onOpenMap;

  @override
  ConsumerState<WorkbenchIslands> createState() => _WorkbenchIslandsState();
}

class _WorkbenchIslandsState extends ConsumerState<WorkbenchIslands> {
  final _reporter = IslandsReporter();
  String _search = '';
  bool? _listOpen;
  bool _hidden = false;

  void _leave() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      context.go(AppRoutes.campaign(widget.campaignId));
    }
  }

  @override
  Widget build(BuildContext context) {
    _reporter.report(context, widget.stackKey, () => mounted);
    final listOpen = _search.isNotEmpty || (_listOpen ?? !widget.compact);
    final desktop = ref.watch(desktopUiProvider);
    final map = widget.map;
    final brush = widget.brush;
    return Stack(
      children: [
        if (_hidden)
          Positioned(
            left: 16,
            top: 16,
            key: _reporter.maps,
            child: TableIsland(
              key: const Key('island-maps-folded'),
              padding: const EdgeInsets.all(4),
              child: IconButton(
                key: const Key('workbench-maps-show'),
                tooltip: context.l10n.mapsWorkbenchShowPanel,
                onPressed: () => setState(() => _hidden = false),
                icon: const AppIcon(AppIcons.map),
              ),
            ),
          )
        else
          Positioned(
            left: 16,
            top: 16,
            child: KeyedSubtree(
              key: _reporter.maps,
              child: MapsIsland(
                width: widget.width,
                listOpen: listOpen,
                onToggleList: () => setState(() => _listOpen = !listOpen),
                current: map,
                maps: widget.maps,
                tree: widget.tree,
                search: _search,
                currentId: widget.mapId,
                onSearch: (text) => setState(() => _search = text),
                onOpen: widget.onOpenMap,
                onBack: desktop ? () => setState(() => _hidden = true) : _leave,
                hides: desktop,
                onPickParent: widget.canWrite
                    ? (id) => pickMapParent(
                        context,
                        ref,
                        campaignId: widget.campaignId,
                        mapId: id,
                        maps: widget.maps,
                        tree: widget.tree,
                      )
                    : null,
              ),
            ),
          ),
        Positioned(
          right: 16,
          top: 16,
          child: TableStatusIsland(
            key: _reporter.table,
            width: widget.width,
            hasTable: widget.hasTable,
            state: widget.projector,
            live: widget.live,
            framed: widget.framed,
            viewAsPlayers: widget.viewAsPlayers,
            onViewAsPlayers: widget.onViewAsPlayers,
            onBring: map == null || brush == null
                ? null
                : () => unawaited(widget.sync.bring(map, brush)),
            onPause: () => unawaited(widget.sync.run((table) => table.togglePause())),
            onPower: () => unawaited(
              widget.sync.run((table) => widget.projector.open ? table.close() : table.open()),
            ),
          ),
        ),
        Positioned(
          left: 16,
          right: 16,
          bottom: 16,
          child: Center(
            child: ToolsIsland(
              key: _reporter.tools,
              compact: widget.compact,
              tool: widget.tool,
              brush: brush,
              editable: widget.canWrite && !widget.viewAsPlayers,
              onTool: widget.onTool,
              onHelp: () => unawaited(showTableShortcutSheet(context)),
            ),
          ),
        ),
      ],
    );
  }
}

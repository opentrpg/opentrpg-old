import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/connectivity.dart';
import '../../../../core/projector/table_projector.dart';
import '../../../../core/storage/local_preferences.dart';
import '../../../../core/systems/system_registry.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/ui/app_message.dart';
import '../../../../l10n/core_l10n.dart';
import '../../../lore/data/lore_controllers.dart';
import '../../data/fog.dart';
import '../../data/maps_controllers.dart';
import '../campaign_table_page.dart';
import 'fog_brush.dart';
import 'fog_brush_keeper.dart';
import 'stage_frame.dart';
import 'table_shortcuts.dart';
import 'table_sync.dart';
import 'workbench_commands.dart';
import 'workbench_table.dart';
import 'workbench_tree.dart';

class MapWorkbench extends ConsumerStatefulWidget {
  const MapWorkbench({super.key, required this.campaignId, required this.initialMapId});

  final String campaignId;
  final String initialMapId;

  @override
  ConsumerState<MapWorkbench> createState() => _MapWorkbenchState();
}

class _MapWorkbenchState extends ConsumerState<MapWorkbench> {
  late String _mapId = widget.initialMapId;
  final _transform = TransformationController();
  final _keys = FocusNode(debugLabel: 'map-table');
  final _tableKey = GlobalKey();
  final _frame = StageFrame();
  MapTool _tool = MapTool.move;
  bool _viewAsPlayers = false;
  MapFogImage? _lastFog;
  late final _keeper = FogBrushKeeper(
    ref: ref,
    isMounted: () => mounted,
    onChange: () {
      if (mounted) setState(() {});
    },
    onConflict: () => _notify((l10n) => l10n.mapsTableFogConflict, 'fog-conflict'),
    onError: () => _notify((l10n) => l10n.mapsFogSaveError, 'fog-error'),
  );
  late final _sync = TableSync(
    ref: ref,
    transform: _transform,
    frame: _frame,
    isMounted: () => mounted,
    mapId: () => _mapId,
    brush: () => _keeper.brush,
    lastFog: () => _lastFog,
    notify: _notify,
  );

  @override
  void initState() {
    super.initState();
    _transform.addListener(_onTransform);
    _rememberMap();
  }

  void _rememberMap() => ref
      .read(localPreferencesProvider)
      ?.setString(lastTableMapKey(widget.campaignId), _mapId)
      .ignore();

  @override
  void dispose() {
    _transform
      ..removeListener(_onTransform)
      ..dispose();
    _keys.dispose();
    _sync.dispose();
    _keeper.dispose();
    super.dispose();
  }

  void _onTransform() {
    if (!mounted) return;
    setState(() {});
    _sync.followFraming();
  }

  void _notify(String Function(CoreLocalizations l10n) text, String key) {
    if (mounted) showAppMessage(context, text(context.l10n), key: Key(key));
  }

  void _switchMap(String id) {
    if (id == _mapId) return;
    setState(() {
      _mapId = id;
      _lastFog = null;
      _transform.value = Matrix4.identity();
    });
    _rememberMap();
  }

  void _setTool(MapTool tool) {
    if (_viewAsPlayers && tool != MapTool.move) return;
    if (tool != MapTool.move && !ref.read(canWriteProvider)) return;
    setState(() => _tool = tool);
  }

  void _toggleViewAsPlayers() => setState(() {
    _viewAsPlayers = !_viewAsPlayers;
    if (_viewAsPlayers) _tool = MapTool.move;
  });

  @override
  Widget build(BuildContext context) {
    final mapAsync = ref.watch(mapDetailControllerProvider(_mapId));
    ref.watch(loreControllerProvider(widget.campaignId));
    final maps = ref.watch(mapsControllerProvider(widget.campaignId)).value ?? const [];
    final projector = ref.watch(tableProjectorProvider);
    final hasTable = ref.watch(projectorOutputProvider) != null;
    final canWrite = ref.watch(canWriteProvider);
    final map = mapAsync.value?.id == _mapId ? mapAsync.value : null;
    final brush = map == null ? null : _keeper.forMap(map);
    final fogVersion = map?.fogVersion;
    final fog = fogVersion == null
        ? null
        : ref.watch(mapFogProvider((mapId: _mapId, version: fogVersion))).value ?? _lastFog;
    _lastFog = fog;
    if (brush != null) _keeper.sync(brush, fog, fogVersion);
    final tree = workbenchTree(ref, widget.campaignId, maps, map);
    final onTable = projector.live;
    final live =
        map != null &&
        brush != null &&
        projector.open &&
        !projector.paused &&
        onTable != null &&
        onTable.mapId == map.id;
    if (map != null && brush != null && projector.open && onTable?.mapId == map.id) {
      _sync.followLive(map, brush, brush.mask ?? fog?.mask);
    }
    final framed = live && _sync.framedAsTable(onTable);

    return Scaffold(
      key: const Key('map-workbench'),
      backgroundColor: context.tokens.obsidian,
      body: ref
          .watch(campaignSystemUiProvider(widget.campaignId))
          .mapTable(
            context,
            widget.campaignId,
            table: TableShortcutScope(
              focusNode: _keys,
              actions: workbenchCommands(
                ref,
                map: map,
                brush: brush,
                tool: _tool,
                sync: _sync,
                onTool: _setTool,
                onViewAsPlayers: _toggleViewAsPlayers,
                onHelp: () =>
                    unawaited(showTableShortcutSheet(_tableKey.currentContext ?? context)),
              ),
              child: WorkbenchTable(
                stackKey: _tableKey,
                campaignId: widget.campaignId,
                mapId: _mapId,
                mapState: mapAsync,
                fog: fog,
                maps: maps,
                tree: tree,
                brush: brush,
                sync: _sync,
                tool: _tool,
                canWrite: canWrite,
                viewAsPlayers: _viewAsPlayers,
                hasTable: hasTable,
                projector: projector,
                live: live,
                framed: framed,
                transform: _transform,
                frame: _frame,
                keys: _keys,
                onTool: _setTool,
                onViewAsPlayers: _toggleViewAsPlayers,
                onOpenMap: _switchMap,
              ),
            ),
          ),
    );
  }
}

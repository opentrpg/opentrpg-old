import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart' show kPrimaryButton;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/content/content_visibility.dart';
import '../../../../core/files/file_disk_cache.dart';
import '../../../../core/network/api_error.dart';
import '../../../../core/network/connectivity.dart';
import '../../../../core/projector/table_projector.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/systems/system_registry.dart';
import '../../../../core/theme/app_icon.dart';
import '../../../../core/theme/components.dart';
import '../../../../core/theme/icons.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/theme/typography.dart';
import '../../../../core/ui/app_message.dart';
import '../../../../core/ui/content_widgets.dart';
import '../../../campaigns/ui/confirm_dialog.dart';
import '../../../campaigns/ui/feedback.dart';
import '../../../lore/data/lore_controllers.dart';
import '../../../../core/storage/local_preferences.dart';
import '../../../desktop/data/desktop_workspace.dart';
import '../campaign_table_page.dart';
import '../../data/fog.dart';
import '../../data/map_tree_controllers.dart';
import '../../data/maps_controllers.dart';
import '../../data/maps_repository.dart';
import '../../data/models.dart';
import '../../domain/map_tree.dart';
import '../map_canvas.dart';
import '../map_pin_actions.dart';
import '../map_viewer_page.dart' show fitMapImage, mapAsPlayersSee;
import 'fog_brush.dart';
import 'table_islands.dart';
import 'table_shortcuts.dart';

/// The map table of the DM on a wide window (the desktop): the map viewer of
/// the core, with its fog, takes the whole window and the tools float over it
/// in islands. Top left, the map and the list of maps; top right, the table
/// (TV or projector) and "Ver como jugadores"; at the bottom, Mover, Nuevo
/// punto, Revelar, Cubrir, the brush size and Deshacer. Single-key shortcuts
/// ([tableShortcuts], "?" shows them) are off while a text field has focus.
///
/// Nothing reaches the table without "Llevar a la mesa" (`L`): moving the
/// camera, switching maps, painting fog or adding pins only change this
/// window. When what the table shows is what the DM sees, a border says
/// "En vivo en la mesa".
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

  /// The stack of the table, inside what the game system puts around it: the
  /// sheet of "?" opens from here to list the keys of that frame too.
  final _tableKey = GlobalKey();

  /// The islands, measured after each frame for what floats over the map
  /// ([TableIslands]).
  final _mapsIslandKey = GlobalKey();
  final _tableIslandKey = GlobalKey();
  final _toolsIslandKey = GlobalKey();
  MapTool _tool = MapTool.move;
  bool _viewAsPlayers = false;
  String _search = '';

  /// The list of maps, opened or closed by the DM; null follows the room the
  /// map has (closed in a narrow table).
  bool? _mapsListOpen;

  /// On a computer the panel of maps folds into a button (the tabs and the
  /// sidebar do the leaving); on a tablet its arrow leaves the table.
  bool _mapsHidden = false;

  /// Below this width of the map the islands go compact: the list of maps
  /// closes, the two top islands share the width and the tools lose their
  /// words. A laptop with the initiative and a sheet open lands here.
  static const _compactWidth = 680.0;

  /// The "En vivo" badge only fits between the top islands from this width;
  /// below, the status of the table island says it.
  static const _liveBadgeWidth = 840.0;

  String? _draggingId;
  Offset _dragPosition = Offset.zero;

  FogBrush? _brush;
  MapFogImage? _lastFog;

  /// Content (fog and pins) of the map on the table as last sent, and the
  /// pending live update of the TV.
  String? _sentContent;
  Timer? _liveTimer;

  /// Pending framing for the TV while the DM zooms or pans a live map.
  Timer? _viewTimer;
  ({MapFogImage? fog, int? version})? _loaded;

  /// Pointer over the map while painting (to draw the brush), in the
  /// coordinates of the viewport, and the last point of the stroke, in those
  /// of the image.
  Offset? _hover;
  Offset? _lastDab;
  Size _viewport = Size.zero;
  Size _image = Size.zero;

  @override
  void initState() {
    super.initState();
    // The framing is part of what the table shows: "En vivo" follows it.
    _transform.addListener(_onTransform);
    _rememberMap();
  }

  /// "Mesa" opens again on this map ([CampaignTablePage]).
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
    _liveTimer?.cancel();
    _viewTimer?.cancel();
    final brush = _brush;
    if (brush != null) {
      brush.removeListener(_onBrush);
      unawaited(brush.save().whenComplete(brush.dispose));
    }
    super.dispose();
  }

  void _onTransform() {
    if (!mounted) return;
    setState(() {});
    _followFraming();
  }

  /// While the map open here is live on the table, the TV follows the DM's
  /// zoom and pan (wheel, pinch, touchpad or keys), at most every 40 ms.
  void _followFraming() {
    if (_viewTimer?.isActive ?? false) return;
    _viewTimer = Timer(const Duration(milliseconds: 40), () {
      if (!mounted) return;
      final live = ref.read(tableProjectorProvider).live;
      if (live == null || live.mapId != _mapId) return;
      unawaited(_table((table) => table.reframe(_mapId, _viewRect())));
    });
  }

  void _onBrush() {
    if (mounted) setState(() {});
  }

  MapPinActions get _pins => MapPinActions(
    context: context,
    ref: ref,
    campaignId: widget.campaignId,
    mapId: _mapId,
    onOpenMap: _switchMap,
  );

  /// The brush of [map], made when the map is first shown. The one of the
  /// previous map saves what is left before it goes.
  FogBrush _brushFor(MapDetail map) {
    final current = _brush;
    if (current != null && current.mapId == map.id) return current;
    if (current != null) {
      current.removeListener(_onBrush);
      unawaited(current.save().whenComplete(current.dispose));
    }
    final brush = FogBrush(
      mapId: map.id,
      aspectRatio: map.aspectRatio,
      repository: ref.read(mapsRepositoryProvider),
      onConflict: () => _onFogConflict(map.id),
      onError: (_) => _message(
        'No se pudo guardar la niebla. Se volverá a intentar con el próximo trazo.',
        key: 'fog-error',
      ),
      onSaved: (version) {
        // The last save of a map already closed has nobody to tell.
        if (mounted) ref.read(mapDetailControllerProvider(map.id).notifier).setFogVersion(version);
      },
    )..addListener(_onBrush);
    _brush = brush;
    _loaded = null;
    return brush;
  }

  void _onFogConflict(String mapId) {
    if (!mounted) return;
    ref.invalidate(mapDetailControllerProvider(mapId));
    _message(
      'La niebla cambió en otro dispositivo: se recargó la última versión.',
      key: 'fog-conflict',
    );
  }

  /// "¿De qué mapa cuelga?": by its pins (automatic), at the top, or under
  /// another map that is not below it. Kept on this device. Its last option
  /// hides the map from the players or shows it to them, after a warning.
  Future<void> _pickParent(String mapId, List<MapSummary> maps, MapTree tree) async {
    final map = maps.firstWhere((m) => m.id == mapId);
    final name = map.name;
    final hidden = map.visibility.isDmOnly;
    final overrides = ref.read(mapParentOverridesProvider(widget.campaignId));
    final blocked = {mapId, ...tree.descendants(mapId)};
    final byId = {for (final m in maps) m.id: m};
    // Ids for the dialog: null for "Según sus puntos", '' for the top.
    const automatic = '\u0000auto';
    const visibility = '\u0000visibility';
    final current = overrides[mapId] ?? automatic;
    final picked = await showDialog<String>(
      context: context,
      builder: (context) {
        // Every row closes the dialog, the chosen one too.
        Widget option(String value, String label, {int depth = 0, Key? key}) => ListTile(
          key: key,
          dense: true,
          selected: value == current,
          contentPadding: EdgeInsetsDirectional.only(start: 16.0 + 16.0 * depth, end: 16),
          leading: Icon(value == current ? Icons.radio_button_checked : Icons.radio_button_unchecked, size: 20),
          minLeadingWidth: 20,
          title: Text(label),
          onTap: () => Navigator.of(context).pop(value),
        );
        return SimpleDialog(
          key: const Key('map-parent-dialog'),
          title: Text('¿De qué mapa cuelga $name?'),
          children: [
            option(automatic, 'Según sus puntos (automático)', key: const Key('map-parent-auto')),
            option('', 'Arriba de todo', key: const Key('map-parent-top')),
            const Divider(),
            for (final node in tree.flatten())
              if (!blocked.contains(node.id) && byId[node.id] != null)
                option(
                  node.id,
                  byId[node.id]!.name,
                  depth: node.depth,
                  key: Key('map-parent-${node.id}'),
                ),
            const Divider(),
            ListTile(
              key: const Key('map-visibility-toggle'),
              dense: true,
              leading: Icon(hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 20),
              minLeadingWidth: 20,
              title: Text(hidden ? 'Mostrar a los jugadores' : 'Ocultar a los jugadores'),
              subtitle: Text(hidden ? 'Ahora es solo del DM' : 'Ahora lo ven los jugadores'),
              onTap: () => Navigator.of(context).pop(visibility),
            ),
          ],
        );
      },
    );
    if (picked == null || !mounted) return;
    if (picked == visibility) return _toggleVisibility(map);
    ref
        .read(mapParentOverridesProvider(widget.campaignId).notifier)
        .pick(mapId, picked == automatic ? null : picked);
  }

  /// Hides [map] from the players or shows it to them, once the DM accepts
  /// the warning.
  Future<void> _toggleVisibility(MapSummary map) async {
    final hidden = map.visibility.isDmOnly;
    final confirmed = await confirmAction(
      context,
      title: hidden ? 'Mostrar «${map.name}» a los jugadores' : 'Ocultar «${map.name}» a los jugadores',
      message: hidden
          ? 'Los jugadores van a poder ver este mapa y sus puntos visibles en sus dispositivos. '
                'Revisa que no muestre nada que todavía no deban descubrir.'
          : 'Los jugadores van a dejar de ver este mapa y sus puntos en sus dispositivos. '
                'La mesa (TV o proyector) no cambia: solo muestra lo que llevas con "Llevar a la mesa".',
      confirmLabel: hidden ? 'Mostrar' : 'Ocultar',
    );
    if (!confirmed || !mounted) return;
    await runAction(
      context,
      () => ref
          .read(mapsControllerProvider(widget.campaignId).notifier)
          .edit(map.id, visibility: hidden ? ContentVisibility.players : ContentVisibility.dmOnly),
      success: hidden ? 'Los jugadores ya ven «${map.name}».' : '«${map.name}» quedó solo para el DM.',
      describe: describeContentError,
    );
  }

  /// Runs an action of the table, telling the DM when the window fails.
  Future<void> _table(Future<void> Function(TableProjectorController table) action) async {
    try {
      await action(ref.read(tableProjectorProvider.notifier));
    } catch (_) {
      _message('No se pudo abrir o actualizar la ventana de la mesa.', key: 'table-error');
    }
  }

  void _message(String text, {required String key}) {
    if (mounted) showAppMessage(context, text, key: Key(key));
  }

  void _switchMap(String id) {
    if (id == _mapId) return;
    setState(() {
      _mapId = id;
      _draggingId = null;
      _lastFog = null;
      _hover = null;
      _transform.value = Matrix4.identity();
    });
    _rememberMap();
  }

  void _leave() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      context.go(AppRoutes.campaign(widget.campaignId));
    }
  }

  void _setTool(MapTool tool) {
    if (_viewAsPlayers && tool != MapTool.move) return;
    if (tool != MapTool.move && !ref.read(canWriteProvider)) return;
    setState(() {
      _tool = tool;
      _hover = null;
      _draggingId = null;
    });
  }

  void _toggleViewAsPlayers() => setState(() {
    _viewAsPlayers = !_viewAsPlayers;
    _draggingId = null;
    _hover = null;
    if (_viewAsPlayers) _tool = MapTool.move;
  });

  // -- Framing --------------------------------------------------------------

  /// The part of the map in the window, relative to the map (0..1).
  Rect _viewRect() {
    if (_image.isEmpty) return const Rect.fromLTWH(0, 0, 1, 1);
    final topLeft = _transform.toScene(Offset.zero);
    final bottomRight = _transform.toScene(Offset(_viewport.width, _viewport.height));
    final dx = (_viewport.width - _image.width) / 2;
    final dy = (_viewport.height - _image.height) / 2;
    double x(double v) => ((v - dx) / _image.width).clamp(0.0, 1.0);
    double y(double v) => ((v - dy) / _image.height).clamp(0.0, 1.0);
    return Rect.fromLTRB(x(topLeft.dx), y(topLeft.dy), x(bottomRight.dx), y(bottomRight.dy));
  }

  /// The pins of [map] the table may show: those the players would get.
  List<TableScenePin> _tablePins(MapDetail map, FogMask? mask) => [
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

  /// What the table shows of [map] besides the framing: the fog (its
  /// revision and the edits of this window) and the pins the players get.
  String _signature(MapDetail map, FogBrush brush, FogMask? mask) {
    String f(double v) => v.toStringAsFixed(3);
    final pins = _tablePins(map, mask)
        .map(
          (p) => '${f(p.x)},${f(p.y)},${p.title},${p.icon},${p.color},'
              '${p.labelOffsetX},${p.labelOffsetY}',
        )
        .join(';');
    return [map.id, map.fogVersion, brush.edits, pins].join('|');
  }

  /// Whether the DM frames the map as the table does (within a hair).
  bool _framedAsTable(TableScene scene) {
    final view = _viewRect();
    const tolerance = 0.002;
    return (view.left - scene.view.left).abs() < tolerance &&
        (view.top - scene.view.top).abs() < tolerance &&
        (view.right - scene.view.right).abs() < tolerance &&
        (view.bottom - scene.view.bottom).abs() < tolerance;
  }

  /// The map on the table is the one open here and its content changed:
  /// the TV follows (at most every 250 ms while painting), keeping the
  /// framing the DM brought.
  void _followLive(MapDetail map, FogBrush brush, FogMask? mask) {
    final content = _signature(map, brush, mask);
    if (content == _sentContent || (_liveTimer?.isActive ?? false)) return;
    _liveTimer = Timer(const Duration(milliseconds: 250), () async {
      final live = ref.read(tableProjectorProvider).live;
      final current = _brush;
      final detail = ref.read(mapDetailControllerProvider(_mapId)).value;
      if (!mounted || live == null || current == null || detail == null || detail.id != live.mapId) {
        return;
      }
      final nowMask = current.mask ?? _lastFog?.mask;
      final signature = _signature(detail, current, nowMask);
      _sentContent = signature;
      await _table(
        (table) => table.refresh(
          live.withContent(
            fog: current.mask?.encodePng() ?? _lastFog?.png,
            pins: _tablePins(detail, nowMask),
            signature: signature,
          ),
        ),
      );
    });
  }

  /// "Llevar a la mesa" (`L`): the only thing that changes the table.
  Future<void> _bringToTable(MapDetail map, FogBrush brush) async {
    final mask = brush.mask ?? _lastFog?.mask;
    final signature = _signature(map, brush, mask);
    final view = _viewRect();
    final pins = _tablePins(map, mask);
    final fog = brush.mask?.encodePng() ?? _lastFog?.png;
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
      _message('En la mesa: ${map.name}', key: 'table-brought');
    } catch (_) {
      _message('No se pudo llevar el mapa a la mesa.', key: 'table-error');
    }
  }

  // -- Painting -------------------------------------------------------------

  double get _scale => _transform.value.getMaxScaleOnAxis();

  /// Radius of the brush relative to the map's width.
  double _radius(FogBrush brush) => brush.size / 2 / _scale / _image.width;

  void _dab(FogBrush brush, Offset local) {
    final radius = _radius(brush);
    final from = _lastDab ?? local;
    // Dabs close enough to leave no gaps when the mouse moves fast.
    final step = math.max(1.0, brush.size / 4 / _scale);
    final count = math.max(1, ((local - from).distance / step).ceil());
    for (var i = 1; i <= count; i++) {
      final point = Offset.lerp(from, local, i / count)!;
      brush.paint(Offset(point.dx / _image.width, point.dy / _image.height), radius, _tool);
    }
    _lastDab = local;
  }

  void _strokeStart(FogBrush brush, PointerDownEvent event) {
    if (event.buttons & kPrimaryButton == 0 || _image.isEmpty) return;
    brush.beginStroke(_tool);
    _lastDab = null;
    _dab(brush, event.localPosition);
  }

  void _strokeMove(FogBrush brush, PointerMoveEvent event) {
    if (_lastDab == null && event.buttons & kPrimaryButton == 0) return;
    if (event.buttons & kPrimaryButton == 0) return;
    _dab(brush, event.localPosition);
  }

  void _strokeEnd(FogBrush brush) {
    if (_lastDab == null) return;
    _lastDab = null;
    brush.endStroke();
  }

  /// After the frame, where the islands ended up, for the windows that float
  /// over the map ([TableIslands]).
  /// [inner] is inside what the game system puts around the table.
  void _reportIslands(BuildContext inner) {
    final islands = TableIslands.maybeOf(inner);
    if (islands == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final stack = _tableKey.currentContext?.findRenderObject();
      if (stack is! RenderBox || !stack.hasSize) return;
      Rect? rectOf(GlobalKey key) {
        final box = key.currentContext?.findRenderObject();
        if (box is! RenderBox || !box.hasSize || !box.attached) return null;
        return box.localToGlobal(Offset.zero, ancestor: stack) & box.size;
      }

      islands.value = TableIslandsLayout(
        maps: rectOf(_mapsIslandKey),
        table: rectOf(_tableIslandKey),
        tools: rectOf(_toolsIslandKey),
      );
    });
  }

  // -- Build ----------------------------------------------------------------

  Map<TableCommand, VoidCallback?> _commands(MapDetail? map, FogBrush? brush) {
    final projector = ref.read(tableProjectorProvider);
    final hasTable = ref.read(projectorOutputProvider) != null;
    final painting = brush != null && _tool.paintsFog;
    return {
      TableCommand.move: () => _setTool(MapTool.move),
      TableCommand.newPin: () => _setTool(MapTool.pin),
      TableCommand.reveal: () => _setTool(MapTool.reveal),
      TableCommand.cover: () => _setTool(MapTool.cover),
      TableCommand.undo: brush != null && brush.canUndo ? brush.undo : null,
      TableCommand.brushSmaller: painting ? brush.shrink : null,
      TableCommand.brushBigger: painting ? brush.grow : null,
      TableCommand.viewAsPlayers: _toggleViewAsPlayers,
      TableCommand.bringToTable: hasTable && map != null && brush != null
          ? () => unawaited(_bringToTable(map, brush))
          : null,
      TableCommand.pauseTable: hasTable && projector.open
          ? () => unawaited(_table((table) => table.togglePause()))
          : null,
      TableCommand.help: () => unawaited(showTableShortcutSheet(_tableKey.currentContext ?? context)),
    };
  }

  @override
  Widget build(BuildContext context) {
    final mapAsync = ref.watch(mapDetailControllerProvider(_mapId));
    // Loaded here so `[[slug]]` links in notes resolve and the pin form can
    // list entries and other maps.
    ref.watch(loreControllerProvider(widget.campaignId));
    final maps = ref.watch(mapsControllerProvider(widget.campaignId)).value ?? const [];
    final projector = ref.watch(tableProjectorProvider);
    final hasTable = ref.watch(projectorOutputProvider) != null;
    final canWrite = ref.watch(canWriteProvider);
    final tokens = context.tokens;

    final map = mapAsync.value?.id == _mapId ? mapAsync.value : null;
    final brush = map == null ? null : _brushFor(map);
    final fogVersion = map?.fogVersion;
    final fog = fogVersion == null
        ? null
        : ref.watch(mapFogProvider((mapId: _mapId, version: fogVersion))).value ?? _lastFog;
    _lastFog = fog;
    if (brush != null && (_loaded?.fog != fog || _loaded?.version != fogVersion)) {
      _loaded = (fog: fog, version: fogVersion);
      // After the frame: loading notifies the listeners of the brush.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _brush == brush) brush.load(fog, fogVersion);
      });
    }
    final mask = brush?.mask ?? fog?.mask;
    // The tree of maps, from the links of their pins (the open map's, live)
    // and the parents picked by hand on this device.
    final links = {...?ref.watch(mapLinksProvider(widget.campaignId)).value};
    if (map != null) links[map.id] = mapLinksOf(map);
    final tree = MapTree.build(
      [for (final m in maps) m.id],
      links,
      overrides: ref.watch(mapParentOverridesProvider(widget.campaignId)),
    );
    // "En vivo": the map open here is the one on the TV. Its fog and pins
    // reach the TV as they change, and so does the framing (zoom and pan).
    final onTable = projector.live;
    final live =
        map != null &&
        brush != null &&
        projector.open &&
        !projector.paused &&
        onTable != null &&
        onTable.mapId == map.id;
    if (map != null && brush != null && projector.open && onTable?.mapId == map.id) {
      _followLive(map, brush, mask);
    }
    final framed = live && _framedAsTable(onTable);

    return Scaffold(
      key: const Key('map-workbench'),
      backgroundColor: tokens.obsidian,
      // The keys of the table go inside what the game system puts around it,
      // so the keys the table does not take (the turn of a fight) reach it.
      body: ref.watch(campaignSystemUiProvider(widget.campaignId)).mapTable(
        context,
        widget.campaignId,
        table: TableShortcutScope(
          focusNode: _keys,
          actions: _commands(map, brush),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < _compactWidth;
              final islandWidth = compact ? ((constraints.maxWidth - 48) / 2).clamp(180.0, 300.0) : 300.0;
              final listOpen = _search.isNotEmpty || (_mapsListOpen ?? !compact);
              final desktop = ref.watch(desktopUiProvider);
              _reportIslands(context);
              return Stack(
            key: _tableKey,
            children: [
              Positioned.fill(
                child: mapAsync.hasError && map == null
                    ? ContentErrorView(
                        error: mapAsync.error!,
                        onRetry: () => ref.invalidate(mapDetailControllerProvider(_mapId)),
                      )
                    : map == null || brush == null
                    ? const Center(child: CircularProgressIndicator())
                    : _stage(map, brush, fog, canWrite: canWrite),
              ),
              if (live) ...[
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      key: const Key('table-live-border'),
                      decoration: BoxDecoration(border: Border.all(color: tokens.moss, width: 3)),
                    ),
                  ),
                ),
                if (constraints.maxWidth >= _liveBadgeWidth)
                Positioned(
                  top: 16,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: _Island(
                      key: const Key('table-live'),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.circle, size: 10, color: tokens.moss),
                          const SizedBox(width: 8),
                          Text(
                            'En vivo en la mesa',
                            style: Theme.of(context).textTheme.labelLarge
                                ?.copyWith(color: tokens.mossText),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
              if (_mapsHidden)
                Positioned(
                  left: 16,
                  top: 16,
                  key: _mapsIslandKey,
                  child: _Island(
                    key: const Key('island-maps-folded'),
                    padding: const EdgeInsets.all(4),
                    child: IconButton(
                      key: const Key('workbench-maps-show'),
                      tooltip: 'Mostrar el panel de mapas',
                      onPressed: () => setState(() => _mapsHidden = false),
                      icon: const AppIcon(AppIcons.map),
                    ),
                  ),
                )
              else
              Positioned(
                left: 16,
                top: 16,
                child: KeyedSubtree(
                  key: _mapsIslandKey,
                  child: _MapsIsland(
                  width: islandWidth,
                  listOpen: listOpen,
                  onToggleList: () => setState(() => _mapsListOpen = !listOpen),
                  current: map,
                  maps: maps,
                  tree: tree,
                  search: _search,
                  currentId: _mapId,
                  onSearch: (text) => setState(() => _search = text),
                  onOpen: _switchMap,
                  onBack: desktop ? () => setState(() => _mapsHidden = true) : _leave,
                  hides: desktop,
                  onPickParent: canWrite ? (id) => _pickParent(id, maps, tree) : null,
                  ),
                ),
              ),
              Positioned(
                right: 16,
                top: 16,
                child: _TableIsland(
                  key: _tableIslandKey,
                  width: islandWidth,
                  hasTable: hasTable,
                  state: projector,
                  live: live,
                  framed: framed,
                  viewAsPlayers: _viewAsPlayers,
                  onViewAsPlayers: _toggleViewAsPlayers,
                  onBring: map == null || brush == null
                      ? null
                      : () => unawaited(_bringToTable(map, brush)),
                  onPause: () => unawaited(_table((table) => table.togglePause())),
                  onPower: () =>
                      unawaited(_table((table) => projector.open ? table.close() : table.open())),
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 16,
                child: Center(
                  child: _ToolsIsland(
                    key: _toolsIslandKey,
                    compact: compact,
                    tool: _tool,
                    brush: brush,
                    editable: canWrite && !_viewAsPlayers,
                    onTool: _setTool,
                    onHelp: () => unawaited(showTableShortcutSheet(context)),
                  ),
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

  Widget _stage(MapDetail map, FogBrush brush, MapFogImage? fog, {required bool canWrite}) {
    final isDm = !_viewAsPlayers;
    final painting = isDm && canWrite && _tool.paintsFog;
    final mask = brush.mask;
    final shown = _viewAsPlayers ? mapAsPlayersSee(map, mask ?? fog?.mask) : map;
    final opacity = isDm ? dmFogOpacity : 1.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        _viewport = constraints.biggest;
        _image = fitMapImage(_viewport, map.aspectRatio);
        final image = _image;
        final hover = _hover;
        return MouseRegion(
          cursor: painting
              ? SystemMouseCursors.precise
              : _tool == MapTool.pin
              ? SystemMouseCursors.click
              : MouseCursor.defer,
          onHover: painting ? (event) => setState(() => _hover = event.localPosition) : null,
          onExit: (_) {
            if (_hover != null) setState(() => _hover = null);
          },
          child: Listener(
            // A click on the map takes the keys back from the search field.
            onPointerDown: (_) => _keys.requestFocus(),
            onPointerMove: painting
                ? (event) => setState(() => _hover = event.localPosition)
                : null,
            child: Stack(
              children: [
                InteractiveViewer(
                  key: const Key('map-workbench-viewer'),
                  transformationController: _transform,
                  minScale: 1,
                  maxScale: 8,
                  panEnabled: !painting && _draggingId == null,
                  scaleEnabled: _draggingId == null,
                  child: SizedBox(
                    width: _viewport.width,
                    height: _viewport.height,
                    child: Center(
                      child: Listener(
                        onPointerDown: painting ? (event) => _strokeStart(brush, event) : null,
                        onPointerMove: painting ? (event) => _strokeMove(brush, event) : null,
                        onPointerUp: painting ? (_) => _strokeEnd(brush) : null,
                        onPointerCancel: painting ? (_) => _strokeEnd(brush) : null,
                        child: MapCanvas(
                          map: shown,
                          size: image,
                          isDm: isDm,
                          transform: _transform,
                          fog: fog,
                          fogOverlay: mask == null
                              ? null
                              : FogMaskLayer(mask: mask, revision: brush.edits, opacity: opacity),
                          fogOpacity: opacity,
                          draggingId: _draggingId,
                          dragPosition: _dragPosition,
                          pinsInteractive: !painting,
                          onTapAt: isDm && canWrite && _tool == MapTool.pin
                              ? (x, y) => _pins.add(x, y)
                              : null,
                          onTapPin: (pin) => _pins.show(pin, isDm: isDm),
                          onDragStart: isDm && _tool == MapTool.move
                              ? (pin) => setState(() {
                                  _draggingId = pin.id;
                                  _dragPosition = Offset(pin.x, pin.y);
                                })
                              : null,
                          onDragUpdate: (delta) => setState(() {
                            _dragPosition = Offset(
                              (_dragPosition.dx + delta.dx / image.width).clamp(0.0, 1.0),
                              (_dragPosition.dy + delta.dy / image.height).clamp(0.0, 1.0),
                            );
                          }),
                          onDragEnd: (pin) {
                            final target = _dragPosition;
                            setState(() => _draggingId = null);
                            unawaited(_pins.move(pin, target));
                          },
                        ),
                      ),
                    ),
                  ),
                ),
                if (painting && hover != null)
                  Positioned(
                    left: hover.dx - brush.size / 2,
                    top: hover.dy - brush.size / 2,
                    width: brush.size,
                    height: brush.size,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        key: const Key('brush-cursor'),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _tool == MapTool.reveal
                                ? context.tokens.bone
                                : context.tokens.boneMuted,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

typedef _Island = TableIsland;

/// Top left: back, the name of the map with the path to it (World › City ›
/// Building, each step opens with a click), and the maps of the campaign as
/// a tree, with a search field. Right click (or a long press) on a map
/// chooses which map it hangs from.
class _MapsIsland extends StatelessWidget {
  const _MapsIsland({
    required this.width,
    required this.listOpen,
    required this.onToggleList,
    required this.current,
    required this.maps,
    required this.tree,
    required this.search,
    required this.currentId,
    required this.onSearch,
    required this.onOpen,
    required this.onBack,
    this.hides = false,
    required this.onPickParent,
  });

  final double width;

  /// Whether the search and the list show, or only the name and the path.
  final bool listOpen;
  final VoidCallback onToggleList;
  final MapDetail? current;
  final List<MapSummary> maps;
  final MapTree tree;
  final String search;
  final String currentId;
  final ValueChanged<String> onSearch;
  final ValueChanged<String> onOpen;
  final VoidCallback onBack;

  /// Whether the button on the left folds the panel instead of leaving.
  final bool hides;
  final ValueChanged<String>? onPickParent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final byId = {for (final m in maps) m.id: m};
    final query = search.trim().toLowerCase();
    final rows = query.isEmpty
        ? [
            for (final node in tree.flatten())
              if (byId[node.id] case final map?) (map: map, depth: node.depth),
          ]
        : [
            for (final map in maps)
              if (map.name.toLowerCase().contains(query)) (map: map, depth: 0),
          ];
    final path = [
      for (final id in tree.ancestors(currentId)) ?byId[id],
    ];
    return SizedBox(
      width: width,
      child: _Island(
        key: const Key('island-maps'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                IconButton(
                  key: Key(hides ? 'workbench-maps-hide' : 'workbench-back'),
                  tooltip: hides ? 'Ocultar el panel de mapas' : 'Volver',
                  onPressed: onBack,
                  icon: hides ? const Icon(Icons.chevron_left) : const BackButtonIcon(),
                ),
                Expanded(
                  child: Text(
                    current?.name ?? 'Mapa',
                    key: const Key('workbench-map-name'),
                    style: theme.textTheme.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  key: const Key('workbench-maps-toggle'),
                  tooltip: listOpen ? 'Ocultar la lista de mapas' : 'Mostrar la lista de mapas',
                  onPressed: onToggleList,
                  icon: Icon(listOpen ? Icons.expand_less : Icons.expand_more),
                ),
              ],
            ),
            if (path.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
                child: Wrap(
                  key: const Key('workbench-path'),
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    for (final map in path) ...[
                      InkWell(
                        key: Key('workbench-path-${map.id}'),
                        borderRadius: BorderRadius.circular(4),
                        onTap: () => onOpen(map.id),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
                          child: Text(
                            map.name,
                            style: theme.textTheme.bodySmall?.copyWith(color: tokens.arcaneText),
                          ),
                        ),
                      ),
                      Text(' › ', style: theme.textTheme.bodySmall?.copyWith(color: tokens.boneMuted)),
                    ],
                    // Where the path ends: the map open, not a link.
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
                      child: Text(
                        current?.name ?? '',
                        key: const Key('workbench-path-current'),
                        style: theme.textTheme.bodySmall?.copyWith(color: tokens.boneMuted),
                      ),
                    ),
                  ],
                ),
              ),
            if (listOpen) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 4, 4),
              child: TextField(
                key: const Key('workbench-map-search'),
                onChanged: onSearch,
                decoration: const InputDecoration(
                  isDense: true,
                  hintText: 'Buscar mapa',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 320),
              child: ListView(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                children: [
                  for (final row in rows)
                    GestureDetector(
                      onSecondaryTap: onPickParent == null ? null : () => onPickParent!(row.map.id),
                      child: ListTile(
                        key: Key('workbench-map-${row.map.id}'),
                        dense: true,
                        selected: row.map.id == currentId,
                        contentPadding: EdgeInsetsDirectional.only(start: 12.0 + 16.0 * row.depth, end: 12),
                        leading: row.depth == 0
                            ? null
                            : Icon(Icons.subdirectory_arrow_right, size: 16, color: tokens.boneMuted),
                        minLeadingWidth: 16,
                        horizontalTitleGap: 6,
                        title: Text(row.map.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                        subtitle: query.isEmpty || tree.ancestors(row.map.id).isEmpty
                            ? null
                            : Text(
                                [
                                  for (final id in tree.ancestors(row.map.id)) byId[id]?.name ?? '',
                                ].join(' › '),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                        trailing: row.map.visibility.isDmOnly ? const DmOnlyBadge() : null,
                        onTap: () => onOpen(row.map.id),
                        onLongPress: onPickParent == null ? null : () => onPickParent!(row.map.id),
                      ),
                    ),
                  if (rows.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        maps.isEmpty ? 'Aún no hay mapas.' : 'Ningún mapa se llama así.',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                ],
              ),
            ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Top right: the table (TV or projector) and "Ver como jugadores". The
/// status line always says what the table shows.
class _TableIsland extends StatelessWidget {
  const _TableIsland({
    super.key,
    required this.width,
    required this.hasTable,
    required this.state,
    required this.live,
    required this.framed,
    required this.viewAsPlayers,
    required this.onViewAsPlayers,
    required this.onBring,
    required this.onPause,
    required this.onPower,
  });

  final double width;
  final bool hasTable;
  final TableProjectorState state;
  final bool live;

  /// Live and with the framing of the TV: "Llevar a la mesa" changes nothing.
  final bool framed;
  final bool viewAsPlayers;
  final VoidCallback onViewAsPlayers;
  final VoidCallback? onBring;
  final VoidCallback onPause;
  final VoidCallback onPower;

  String get _status {
    final scene = state.live;
    if (!state.open) return 'La mesa está apagada.';
    if (state.paused) return 'En pausa: la mesa no muestra nada.';
    if (scene == null) return 'La mesa espera: aún no has llevado nada.';
    if (live && framed) return 'En vivo en la mesa: ${scene.mapName}';
    if (live) return 'En vivo en la mesa: ${scene.mapName} (la TV tiene otro encuadre; L lleva el tuyo)';
    return 'En la mesa: ${scene.mapName} (no es lo que ves)';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final players = FilterChip(
      key: const Key('map-view-as-players'),
      label: const Text('Ver como jugadores'),
      tooltip: 'Ver como jugadores (J)',
      selected: viewAsPlayers,
      onSelected: (_) => onViewAsPlayers(),
    );
    return SizedBox(
      width: width,
      child: _Island(
        key: const Key('island-table'),
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (hasTable) ...[
              Row(
                children: [
                  AppIcon(AppIcons.screen, size: 20, color: tokens.boneMuted),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _status,
                      key: const Key('table-status'),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: live ? tokens.mossText : tokens.bone,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Tooltip(
                message: 'Llevar a la mesa (L)',
                child: FilledButton.icon(
                  key: const Key('table-bring'),
                  onPressed: onBring,
                  icon: const AppIcon(AppIcons.cast),
                  label: const Text('Llevar a la mesa'),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Tooltip(
                      message: state.paused ? 'Reanudar (B)' : 'Pausa (B)',
                      child: FilledButton.tonalIcon(
                        key: const Key('table-pause'),
                        style: tonalButtonStyle(context),
                        onPressed: state.open ? onPause : null,
                        icon: Icon(state.paused ? Icons.play_arrow : Icons.pause),
                        label: Text(state.paused ? 'Reanudar' : 'Pausa'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Tooltip(
                    message: state.open
                        ? 'Cerrar la ventana de la mesa'
                        : 'Abrir la ventana de la mesa en espera, sin mostrar nada',
                    child: TextButton(
                      key: const Key('table-power'),
                      onPressed: onPower,
                      child: Text(state.open ? 'Apagar' : 'Encender'),
                    ),
                  ),
                ],
              ),
              const Divider(height: 20),
            ],
            Align(alignment: AlignmentDirectional.centerStart, child: players),
          ],
        ),
      ),
    );
  }
}

/// Bottom: the tools, the brush size while painting, "Deshacer", where the
/// fog edits are and the shortcut sheet.
class _ToolsIsland extends StatelessWidget {
  const _ToolsIsland({
    super.key,
    required this.compact,
    required this.tool,
    required this.brush,
    required this.editable,
    required this.onTool,
    required this.onHelp,
  });

  /// Icons only (their names in the tooltips): a narrow table.
  final bool compact;
  final MapTool tool;
  final FogBrush? brush;
  final bool editable;
  final ValueChanged<MapTool> onTool;
  final VoidCallback onHelp;

  static const _icons = {
    MapTool.move: AppIcons.hand,
    MapTool.pin: AppIcons.pin,
    MapTool.reveal: AppIcons.eye,
    MapTool.cover: AppIcons.fog,
  };

  static String _key(MapTool tool) => tableShortcuts
      .firstWhere(
        (s) =>
            s.command ==
            switch (tool) {
              MapTool.move => TableCommand.move,
              MapTool.pin => TableCommand.newPin,
              MapTool.reveal => TableCommand.reveal,
              MapTool.cover => TableCommand.cover,
            },
      )
      .keyLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final brush = this.brush;
    final status = switch (brush?.status) {
      FogSaveStatus.pending => 'Cambios sin guardar',
      FogSaveStatus.saving => 'Guardando la niebla…',
      FogSaveStatus.saved => 'Niebla guardada',
      _ => null,
    };
    return _Island(
      key: const Key('island-tools'),
      // In the narrowest window (1100 dp) with large text, the row scrolls
      // instead of overflowing.
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SegmentedButton<MapTool>(
              showSelectedIcon: false,
              segments: [
                for (final t in MapTool.values)
                  ButtonSegment(
                    value: t,
                    icon: AppIcon(_icons[t]!),
                    label: compact ? null : Text(t.label, key: Key('tool-${t.name}')),
                    tooltip: '${t.label} (${_key(t)})',
                    enabled: t == MapTool.move || editable,
                  ),
              ],
              selected: {tool},
              onSelectionChanged: (selection) => onTool(selection.first),
            ),
            if (brush != null && tool.paintsFog) ...[
              const SizedBox(width: 8),
              IconButton(
                key: const Key('brush-smaller'),
                tooltip: 'Pincel más pequeño ([)',
                onPressed: brush.shrink,
                icon: const Icon(Icons.remove),
              ),
              Text(
                '${brush.size.round()} px',
                key: const Key('brush-size'),
                style: theme.textTheme.labelLarge?.merge(AppTypography.numeric),
              ),
              IconButton(
                key: const Key('brush-bigger'),
                tooltip: 'Pincel más grande (])',
                onPressed: brush.grow,
                icon: const Icon(Icons.add),
              ),
            ],
            const SizedBox(width: 8),
            Tooltip(
              message: 'Deshacer (Ctrl+Z)',
              child: compact
                  ? TextButton(
                      key: const Key('tool-undo'),
                      onPressed: brush != null && brush.canUndo ? brush.undo : null,
                      child: const AppIcon(AppIcons.undo),
                    )
                  : TextButton.icon(
                      key: const Key('tool-undo'),
                      onPressed: brush != null && brush.canUndo ? brush.undo : null,
                      icon: const AppIcon(AppIcons.undo),
                      label: const Text('Deshacer'),
                    ),
            ),
            if (status != null) ...[
              const SizedBox(width: 8),
              Text(
                status,
                key: const Key('fog-status'),
                style: theme.textTheme.bodySmall?.copyWith(color: tokens.boneMuted),
              ),
            ],
            IconButton(
              key: const Key('table-help'),
              tooltip: 'Atajos (?)',
              onPressed: onHelp,
              icon: const Icon(Icons.keyboard_outlined),
            ),
          ],
        ),
      ),
    );
  }
}

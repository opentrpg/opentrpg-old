import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/network/connectivity.dart';
import 'package:opentrpg_core/core/storage/local_preferences.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/reserved_gold.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/theme/typography.dart';
import 'package:opentrpg_core/core/ui/app_message.dart';
import 'package:opentrpg_core/core/ui/empty_state.dart';
import 'package:opentrpg_core/core/ui/floating_panel.dart';
import 'package:opentrpg_core/core/ui/offline_widgets.dart';
import 'package:opentrpg_core/features/activity/roll_history.dart';
import 'package:opentrpg_core/features/campaigns/ui/confirm_dialog.dart';
import 'package:opentrpg_core/features/desktop/data/desktop_workspace.dart';
import 'package:opentrpg_core/features/library/ui/library_documents_panel.dart';
import 'package:opentrpg_core/features/maps/ui/workbench/table_islands.dart';
import 'package:opentrpg_core/features/maps/ui/workbench/table_shortcuts.dart';
import 'package:opentrpg_core/features/session/ui/session_feedback.dart';

import '../encounter_controller.dart';
import '../encounter_models.dart';
import 'add_combatant_dialogs.dart';
import 'attitude_controls.dart';
import 'characters_window.dart';
import 'combatant_sheet.dart';
import 'hp_block.dart';
import 'initiative_panel.dart';
import 'npc_generator_window.dart';
import 'projector_images_window.dart';
import 'tool_rail.dart';

/// The fight of a campaign without a map: the same frame as the map table,
/// with a notice in the middle. The desktop opens the map table instead when
/// the campaign has maps.
class EncounterPage extends StatelessWidget {
  const EncounterPage({super.key, required this.campaignId});

  final String campaignId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: EncounterFrame(
          campaignId: campaignId,
          openPanel: true,
          autofocus: true,
          mapKeys: false,
          leading: const BackButton(),
          center: const EmptyState(
            title: 'Esta campaña no tiene mapas',
            icon: AppIcons.map,
            message: 'El combate se dirige sobre la mesa de mapas, con el mapa en el medio y la '
                'iniciativa al lado. Sube un mapa en Mapas para llevarlo a la mesa.',
          ),
        ),
      ),
    );
  }
}

/// The fight around [center] (phase 45), as the map table of the desktop
/// shows it: the round and the turn on top, the sheet of the selected
/// combatant on the right (with several selected, one "Cambio de vida" for
/// all of them). On a wide screen the tools (the initiative, the characters
/// of the campaign, the PDFs of the library) float over the map in windows that the bar of
/// tools opens and closes ([ToolRail], on the left edge of the map, low, where the islands of
/// the map leave room); the initiative starts open when there is a fight. On a narrow one the initiative takes the place of the
/// map, as on the phone. Nothing of this reaches the table (TV or
/// projector): only "Llevar a la mesa" does.
///
/// Keys ([encounterShortcutHints], listed in the sheet of "?"): T for the
/// next turn, Shift+T for the previous one, Shift+I to roll the initiative of
/// the monsters and NPCs (I alone on a narrow screen), Esc to close the sheet
/// or else the window in front. On a wide screen I, P, D and G open or close
/// the windows of the tools ([TableTool]). Single keys do nothing while a
/// text field has the focus.
class EncounterFrame extends ConsumerStatefulWidget {
  const EncounterFrame({
    super.key,
    required this.campaignId,
    required this.center,
    this.leading,
    this.openPanel = false,
    this.idleTitle = 'Combate',
    this.autofocus = false,
    this.mapKeys = true,
  });

  final String campaignId;

  /// The map table (or what stands for it).
  final Widget center;

  /// Before the title of the bar (the back button of a page).
  final Widget? leading;

  /// Whether the initiative starts open even without a fight.
  final bool openPanel;

  /// The title of the bar while nobody fights ("Mapas" on the map table).
  final String idleTitle;

  /// Whether the frame takes the keys at once: when nothing inside (the map
  /// table) takes them first.
  final bool autofocus;

  /// Whether [center] is the map table, with its keys ([tableShortcuts]):
  /// "Herramientas de la mesa" lists them too.
  final bool mapKeys;

  @override
  ConsumerState<EncounterFrame> createState() => _EncounterFrameState();
}

class _EncounterFrameState extends ConsumerState<EncounterFrame> {
  final Set<String> _selected = {};

  /// The attitude the initiative shows, or null for everyone.
  Attitude? _filter;
  String? _anchor;

  /// Opened or folded by the DM; null follows the fight.
  bool? _panelOpen;

  bool _charactersOpen = false;
  bool _documentsOpen = false;
  bool _npcOpen = false;
  bool _imagesOpen = false;
  bool _rollsOpen = false;

  /// The PDF open in "Documentos", or null for the list.
  String? _documentId;

  /// Where each floating tool was left, in the area of the map.
  final Map<TableTool, Rect> _rects = {};

  /// The floating tools from back to front.
  final List<TableTool> _order = [
    TableTool.initiative,
    TableTool.characters,
    TableTool.documents,
    TableTool.npc,
    TableTool.images,
    TableTool.rolls,
  ];

  /// Whether the windows of the tools fold into the bar (the DM folded it).
  bool _railFolded = false;

  /// Whether the window in front has the focus: a click on it or opening it
  /// gives it, a click on the map takes it away. Esc closes it.
  bool _windowFocused = false;

  /// What the frame saw last, for the keys.
  bool _isWide = false;
  bool _initiativeOpen = false;

  /// Where the islands of the map table are, so the windows open out of
  /// their way.
  final _islands = ValueNotifier(const TableIslandsLayout());

  /// The windows pinned by the DM to a side panel of the map ("Fijar al
  /// costado"), the side of each; the map shrinks to make room for them.
  final Map<TableTool, _DockSide> _docked = {};

  /// The docked windows from top to bottom (of either side).
  final List<TableTool> _dockOrder = [];

  /// The width of each side panel.
  final Map<_DockSide, double> _dockWidth = {_DockSide.left: _sideWidth, _DockSide.right: _sideWidth};

  /// How much of the height of its panel each docked list (initiative,
  /// characters, documents) takes, against the other lists (1 each, until a
  /// divider is dragged).
  final Map<TableTool, double> _dockFlex = {};

  /// The height of each docked window of short content ([_naturalHeight]),
  /// once a divider changed it.
  final Map<TableTool, double> _dockHeight = {};

  /// The height a docked window of short content takes (its header and its
  /// form); the lists share the rest of the panel.
  static const Map<TableTool, double> _naturalHeight = {TableTool.npc: 340};

  /// Where each open floating window was drawn last (its default, until
  /// moved), and the size of the map they float on.
  final Map<TableTool, Rect> _shown = {};
  Size _mapArea = Size.zero;

  /// The "?" of the bar, marked the first time the DM opens the table on
  /// the computer.
  bool _helpHighlight = false;

  static const _helpSeenKey = 'table.helpSeen';

  /// Every window remembers, on this device and for this campaign, where it
  /// floats, its size, whether it was open and whether it is docked; the
  /// side panels, their widths and their order.
  String _windowKey(TableTool tool) => 'table.$_campaignId.window.${tool.name}';
  String get _dockKey => 'table.$_campaignId.dock';

  static const _wide = 900.0;

  /// The initiative and the sheet take the same width, one on each side.
  static const _sideWidth = 360.0;

  String get _campaignId => widget.campaignId;

  EncounterController get _controller => ref.read(encounterControllerProvider(_campaignId).notifier);

  void _select(List<Combatant> visible, Combatant c, SelectMode mode, {required bool wide}) {
    setState(() {
      switch (mode) {
        case SelectMode.single:
          _selected
            ..clear()
            ..add(c.id);
          _anchor = c.id;
        case SelectMode.toggle:
          _selected.contains(c.id) ? _selected.remove(c.id) : _selected.add(c.id);
          _anchor = c.id;
        case SelectMode.range:
          final ids = [for (final v in visible) v.id];
          final from = _anchor == null ? -1 : ids.indexOf(_anchor!);
          final to = ids.indexOf(c.id);
          if (from < 0) {
            _selected.add(c.id);
            _anchor = c.id;
          } else {
            _selected.addAll(ids.sublist(math.min(from, to), math.max(from, to) + 1));
          }
      }
    });
    if (!wide && mode == SelectMode.single) _openSheet(c.id);
  }

  void _openSheet(String combatantId) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => FractionallySizedBox(
        heightFactor: 0.9,
        child: Consumer(
          builder: (context, ref, _) {
            final c = ref.watch(encounterControllerProvider(_campaignId)).value?.byId(combatantId);
            if (c == null) return const SizedBox.shrink();
            return Column(
              children: [
                CombatantSheetHeader(combatant: c),
                Expanded(
                  child: CombatantSheetBody(
                    campaignId: _campaignId,
                    combatant: c,
                    attitude: AttitudeSelector(campaignId: _campaignId, combatant: c),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _editInitiative(Combatant c) async {
    final result = await editInitiative(context, name: c.name, current: c.initiative, bonus: c.initiativeBonus);
    if (result == null || !mounted) return;
    await runTableAction(context, () => _controller.setInitiative(c.id, result.value));
  }

  Future<void> _addCreature() async {
    final pick = await pickCreature(context, _campaignId);
    if (pick == null || !mounted) return;
    await runTableAction(context, () => _controller.addCreature(pick.index, count: pick.count));
  }

  Future<void> _addCharacter(Encounter encounter, {required bool npcs}) async {
    final inFight = {for (final c in encounter.combatants) ?c.characterId};
    final id = await pickCharacter(context, campaignId: _campaignId, inFight: inFight, npcs: npcs);
    if (id == null || !mounted) return;
    await runTableAction(context, () => _controller.addCharacter(id));
  }

  /// d20 + bonus for the monsters and NPCs without initiative. The players
  /// roll their own dice at the table: the DM writes their number on the row.
  Future<void> _rollInitiative(Encounter encounter) async {
    final random = math.Random();
    final pending = [
      for (final c in encounter.combatants)
        if (c.initiative == null && (c.isCreature || c.isNpc)) c,
    ];
    if (pending.isEmpty) {
      final players = encounter.combatants.where((c) => c.initiative == null).length;
      showAppMessage(
        context,
        players == 0
            ? 'Todos tienen iniciativa.'
            : players == 1
            ? 'Falta la iniciativa de un jugador: escribe su tirada en su fila.'
            : 'Faltan las iniciativas de $players jugadores: escribe sus tiradas en sus filas.',
        key: const Key('encounter-all-rolled'),
      );
      return;
    }
    await runTableAction(context, () async {
      for (final c in pending) {
        await _controller.setInitiative(c.id, random.nextInt(20) + 1 + c.initiativeBonus);
      }
    }, success: pending.length == 1 ? 'Iniciativa tirada.' : 'Iniciativa tirada para ${pending.length}.');
  }

  /// "Empezar combate": the panel opens with the whole party in it.
  Future<void> _start() async {
    setState(() {
      _panelOpen = true;
      _front(TableTool.initiative);
    });
    await runTableAction(context, _controller.addParty);
  }

  Future<void> _remove(Combatant c) async {
    final confirmed = await confirmAction(
      context,
      title: 'Sacar del combate',
      message: c.isCreature
          ? '${c.name} sale del combate con su vida y su iniciativa. Para volver hay que sumarlo de nuevo.'
          : '${c.name} sale del combate; su vida queda en su hoja.',
      confirmLabel: 'Sacar',
    );
    if (!confirmed || !mounted) return;
    await runTableAction(context, () => _controller.remove(c.id), success: '${c.name} salió del combate.');
    if (mounted) setState(() => _selected.remove(c.id));
  }

  Future<void> _end() async {
    final confirmed = await confirmAction(
      context,
      title: 'Terminar combate',
      message: 'Salen los monstruos y los PNJ que no son aliados. El grupo se queda, sin '
          'iniciativa, listo para el próximo combate. Nadie pierde sus puntos de golpe.',
      confirmLabel: 'Terminar',
    );
    if (!confirmed || !mounted) return;
    await runTableAction(context, _controller.end, success: 'Combate terminado.');
    if (mounted) setState(_selected.clear);
  }

  @override
  void initState() {
    super.initState();
    _islands.addListener(_onIslands);
    _restoreWindows();
    final prefs = ref.read(localPreferencesProvider);
    if (ref.read(desktopUiProvider) && prefs != null && !(prefs.getBool(_helpSeenKey) ?? false)) {
      _helpHighlight = true;
      unawaited(prefs.setBool(_helpSeenKey, true));
    }
  }

  /// The windows where they were left, open if they were, docked if they
  /// were.
  void _restoreWindows() {
    final prefs = ref.read(localPreferencesProvider);
    if (prefs == null) return;
    for (final tool in TableTool.values) {
      final raw = prefs.getString(_windowKey(tool));
      if (raw == null) continue;
      try {
        final json = jsonDecode(raw) as Map<String, dynamic>;
        double? n(String k) => (json[k] as num?)?.toDouble();
        final (left, top, width, height) = (n('left'), n('top'), n('width'), n('height'));
        if (left != null && top != null && width != null && height != null) {
          _rects[tool] = Rect.fromLTWH(left, top, width, height);
        }
        if (_DockSide.values.asNameMap()[json['dock']] case final side?) _docked[tool] = side;
        if (n('flex') case final flex?) _dockFlex[tool] = flex;
        if (n('dockHeight') case final height?) _dockHeight[tool] = height;
        if (json['open'] is bool) {
          _setOpen(tool, json['open'] as bool);
          if (json['open'] == true) _front(tool);
        }
      } on Object {
        unawaited(prefs.remove(_windowKey(tool)));
      }
    }
    try {
      final raw = prefs.getString(_dockKey);
      final json = raw == null ? const <String, dynamic>{} : jsonDecode(raw) as Map<String, dynamic>;
      for (final side in _DockSide.values) {
        if ((json[side.name] as num?)?.toDouble() case final width?) _dockWidth[side] = width;
      }
      final names = TableTool.values.asNameMap();
      for (final name in (json['order'] as List<dynamic>? ?? const [])) {
        if (names[name] case final tool? when _docked.containsKey(tool) && !_dockOrder.contains(tool)) {
          _dockOrder.add(tool);
        }
      }
    } on Object {
      unawaited(prefs.remove(_dockKey));
    }
    for (final tool in _docked.keys) {
      if (!_dockOrder.contains(tool)) _dockOrder.add(tool);
    }
    // One panel only (docked on both sides by an older version): the one of
    // the initiative, or the left one.
    if (_docked.values.toSet().length > 1) {
      final side = _docked[TableTool.initiative] ?? _DockSide.left;
      for (final tool in _docked.keys.toList()) {
        _docked[tool] = side;
        _persist(tool);
      }
    }
  }

  /// Saves where [tool] is: after it moves, resizes, opens, closes, docks or
  /// is released. Always: the pin docks, it does not decide the memory.
  void _persist(TableTool tool) {
    final prefs = ref.read(localPreferencesProvider);
    if (prefs == null) return;
    final rect = _rects[tool] ?? _shown[tool];
    unawaited(
      prefs.setString(
        _windowKey(tool),
        jsonEncode({
          if (rect != null) ...{
            'left': rect.left,
            'top': rect.top,
            'width': rect.width,
            'height': rect.height,
          },
          'open': _isOpen(tool),
          if (_docked[tool] case final side?) 'dock': side.name,
          'flex': ?_dockFlex[tool],
          'dockHeight': ?_dockHeight[tool],
        }),
      ),
    );
  }

  /// Saves the side panels: their widths and the order of their windows.
  void _persistDock() {
    final prefs = ref.read(localPreferencesProvider);
    if (prefs == null) return;
    unawaited(
      prefs.setString(
        _dockKey,
        jsonEncode({
          for (final MapEntry(:key, :value) in _dockWidth.entries) key.name: value,
          'order': [for (final tool in _dockOrder) tool.name],
        }),
      ),
    );
  }

  /// The pin: docks [tool] below the others in the side panel; without one,
  /// a panel on the side of the map nearest to where it floats (left, beside
  /// the bar of tools, or right). A single panel: the map does not shrink
  /// twice. Docked, lets it float again where it floated last.
  void _togglePin(TableTool tool) {
    setState(() {
      if (_docked.remove(tool) != null) {
        _dockOrder.remove(tool);
      } else {
        final rect = _rects[tool] ?? _shown[tool];
        // Kept for when it floats again, also when it never moved.
        if (rect != null) _rects[tool] = rect;
        final center = rect?.center.dx ?? 0;
        _docked[tool] = _docked.values.firstOrNull ??
            (center <= _mapArea.width / 2 ? _DockSide.left : _DockSide.right);
        _dockOrder
          ..remove(tool)
          ..add(tool);
      }
      _front(tool);
      _windowFocused = true;
    });
    _persist(tool);
    _persistDock();
  }

  /// The divider of [side] (on its inner edge) was dragged by [dx].
  void _resizeDock(_DockSide side, double dx, double maxWidth) {
    setState(() {
      final width = _dockWidth[side]! + (side == _DockSide.left ? dx : -dx);
      _dockWidth[side] = width
          .clamp(FloatingPanel.minSize.width, math.max(FloatingPanel.minSize.width, maxWidth))
          .toDouble();
    });
    _persistDock();
  }

  /// The least a docked list needs: the initiative its buttons and a few
  /// rows; the others their header and a few rows.
  static double _minDockHeight(TableTool tool) => tool == TableTool.initiative ? 460 : 280;

  /// The height of each of [tools] (from top to bottom) in a side panel of
  /// [height]: the windows of short content their own, the lists share the
  /// rest by their weights, none below its minimum; with no list, the last
  /// window fills the panel.
  Map<TableTool, double> _dockHeights(List<TableTool> tools, double height) {
    final room = height - (tools.length - 1) * _DockDivider.thickness;
    final lists = [for (final t in tools) if (!_naturalHeight.containsKey(t)) t];
    final result = <TableTool, double>{
      for (final t in tools)
        if (_naturalHeight.containsKey(t)) t: _dockHeight[t] ?? _naturalHeight[t]!,
    };
    final fixed = result.values.fold<double>(0, (sum, h) => sum + h);
    if (lists.isEmpty) {
      result[tools.last] = math.max(result[tools.last]!, room - (fixed - result[tools.last]!));
      return result;
    }
    // By weight; a list below its minimum takes it from the others.
    var left = math.max(0.0, room - fixed);
    var pending = [...lists];
    while (pending.isNotEmpty) {
      final total = pending.fold<double>(0, (sum, t) => sum + (_dockFlex[t] ?? 1));
      final short = [
        for (final t in pending)
          if (left * (_dockFlex[t] ?? 1) / total < _minDockHeight(t)) t,
      ];
      if (short.isEmpty) {
        for (final t in pending) {
          result[t] = left * (_dockFlex[t] ?? 1) / total;
        }
        break;
      }
      for (final t in short) {
        result[t] = _minDockHeight(t);
        left = math.max(0, left - _minDockHeight(t));
      }
      pending = [for (final t in pending) if (!short.contains(t)) t];
    }
    return result;
  }

  /// The divider between [above] and [below] in a side panel was dragged by
  /// [dy]: a window of short content grows or shrinks; between two lists the
  /// height passes from one to the other. The lists of [tools] keep the
  /// [heights] they have now as their weights.
  void _resizeDocked(
    List<TableTool> tools,
    TableTool above,
    TableTool below,
    double dy,
    Map<TableTool, double> heights,
  ) {
    const minHeight = FloatingPanel.headerHeight + 60;
    setState(() {
      if (_naturalHeight.containsKey(above) || _naturalHeight.containsKey(below)) {
        final (tool, sign) = _naturalHeight.containsKey(above) ? (above, 1.0) : (below, -1.0);
        final height = heights[tool] ?? _dockHeight[tool] ?? _naturalHeight[tool]!;
        _dockHeight[tool] = math.max(minHeight, height + sign * dy);
        return;
      }
      final a = heights[above]!;
      final b = heights[below]!;
      final delta = dy.clamp(_minDockHeight(above) - a, b - _minDockHeight(below)).toDouble();
      for (final t in tools) {
        if (!_naturalHeight.containsKey(t)) _dockFlex[t] = heights[t]!;
      }
      _dockFlex[above] = a + delta;
      _dockFlex[below] = b - delta;
    });
    for (final t in tools) {
      _persist(t);
    }
  }

  @override
  void dispose() {
    _islands
      ..removeListener(_onIslands)
      ..dispose();
    super.dispose();
  }

  void _onIslands() {
    if (mounted) setState(() {});
  }

  bool _isOpen(TableTool tool) => switch (tool) {
    TableTool.initiative => _initiativeOpen,
    TableTool.characters => _charactersOpen,
    TableTool.documents => _documentsOpen,
    TableTool.npc => _npcOpen,
    TableTool.images => _imagesOpen,
    TableTool.rolls => _rollsOpen,
  };

  void _setOpen(TableTool tool, bool open) {
    switch (tool) {
      case TableTool.initiative:
        _panelOpen = open;
      case TableTool.characters:
        _charactersOpen = open;
      case TableTool.documents:
        _documentsOpen = open;
      case TableTool.npc:
        _npcOpen = open;
      case TableTool.images:
        _imagesOpen = open;
      case TableTool.rolls:
        _rollsOpen = open;
    }
  }

  /// The open window in front, if any.
  TableTool? get _frontOpen {
    for (final tool in _order.reversed) {
      if (_isOpen(tool)) return tool;
    }
    return null;
  }

  void _front(TableTool tool) {
    if (_order.last == tool) return;
    _order
      ..remove(tool)
      ..add(tool);
  }

  /// A tool of the bar (or its key): opens it in front; brings it to the
  /// front when it is open behind another one; closes it when it is already
  /// in front.
  void _toggleTool(TableTool tool) {
    final wasOpen = _isOpen(tool);
    setState(() {
      if (wasOpen && _frontOpen == tool) {
        _setOpen(tool, false);
        _initiativeOpen = tool == TableTool.initiative ? false : _initiativeOpen;
        _windowFocused = false;
      } else {
        _setOpen(tool, true);
        _initiativeOpen = tool == TableTool.initiative || _initiativeOpen;
        _front(tool);
        _windowFocused = true;
      }
    });
    if (_isOpen(tool) != wasOpen) _persist(tool);
  }

  /// Closes the window of [tool] (its X, or Esc on the one in front).
  void _closeTool(TableTool tool) {
    setState(() {
      _setOpen(tool, false);
      if (tool == TableTool.initiative) _initiativeOpen = false;
      _windowFocused = false;
    });
    _persist(tool);
  }

  /// The gap of the bar of tools and the windows to the edges of the map.
  static const _inset = 16.0;

  /// The width of the bar of tools, with its island.
  static const _railWidth = ToolRail.buttonSize + 10;

  /// Where [tool] first opens, out of the way of the islands of the map and
  /// of the bar of tools: the initiative on the left, below the maps, down
  /// to the tools of the map; the characters and the NPC beside it; the
  /// documents on the right, below "Ver como jugadores".
  Rect _defaultRect(TableTool tool, Size area) {
    final islands = _islands.value;
    const gap = 12.0;
    final bottom = math.max(
      FloatingPanel.minSize.height,
      (islands.tools?.top ?? area.height - 72) - gap,
    );
    final leftTop = (islands.maps?.bottom ?? 60) + gap;
    final rightTop = (islands.table?.bottom ?? 60) + gap;
    final left = _inset + _railWidth + gap;
    double tall(double top) => math.max(FloatingPanel.minSize.height, bottom - top);
    return switch (tool) {
      TableTool.initiative => Rect.fromLTWH(left, leftTop, _sideWidth, tall(leftTop)),
      TableTool.characters => Rect.fromLTWH(
        left + _sideWidth + gap,
        leftTop,
        340,
        math.min(520, tall(leftTop)),
      ),
      // A page of a PDF wants room: on the right, as tall as the table.
      TableTool.documents => Rect.fromLTWH(
        math.max(left, area.width - _inset - 560),
        rightTop,
        560,
        tall(rightTop),
      ),
      // Small: a name, a race and "Guardar", beside the initiative.
      TableTool.npc => Rect.fromLTWH(left + _sideWidth + gap, leftTop, 340, math.min(360, tall(leftTop))),
      // A grid of pictures, on the right like the documents.
      TableTool.images => Rect.fromLTWH(
        math.max(left, area.width - _inset - 420),
        rightTop,
        420,
        math.min(560, tall(rightTop)),
      ),
      // A narrow list beside the initiative, as tall as the table.
      TableTool.rolls => Rect.fromLTWH(left + _sideWidth + gap, leftTop, 340, tall(leftTop)),
    };
  }

  Future<void> _addMember(String characterId) =>
      runTableAction(context, () => _controller.addCharacter(characterId));

  /// T, Shift+T, Shift+I, the keys of the tools and Esc (see [EncounterFrame]).
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final keys = HardwareKeyboard.instance;
    if (keys.isControlPressed || keys.isAltPressed || keys.isMetaPressed || textFieldHasFocus()) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.escape) {
      if (_selected.isNotEmpty) {
        setState(_selected.clear);
        return KeyEventResult.handled;
      }
      final front = _frontOpen;
      if (_isWide && _windowFocused && front != null) {
        _closeTool(front);
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }
    final tool = TableTool.ofKey(key);
    if (_isWide && tool != null && !keys.isShiftPressed) {
      _toggleTool(tool);
      return KeyEventResult.handled;
    }
    if (key != LogicalKeyboardKey.keyT && key != LogicalKeyboardKey.keyI) return KeyEventResult.ignored;
    final encounter = ref.read(encounterControllerProvider(_campaignId)).value;
    if (encounter == null || encounter.isEmpty || !ref.read(canWriteProvider)) return KeyEventResult.ignored;
    if (key == LogicalKeyboardKey.keyI) {
      unawaited(_rollInitiative(encounter));
    } else if (!keys.isShiftPressed) {
      unawaited(runTableAction(context, _controller.nextTurn));
    } else if (encounter.activeCombatantId != null) {
      unawaited(runTableAction(context, _controller.previousTurn));
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(encounterControllerProvider(_campaignId));
    final encounter = async.value;
    final fighting = encounter != null && !encounter.isEmpty;
    final panelOpen = _panelOpen ?? (widget.openPanel || fighting);
    if (encounter != null) {
      _selected.removeWhere((id) => encounter.byId(id) == null);
      // A filter left without anyone (the last enemy removed) shows everyone again.
      if (_filter != null && !encounter.combatants.any((c) => c.attitude == _filter)) _filter = null;
    }
    final picked = [
      if (encounter != null)
        for (final c in encounter.combatants)
          if (_selected.contains(c.id)) c,
    ];
    final tokens = context.tokens;
    final side = BorderSide(color: tokens.rune);

    _initiativeOpen = panelOpen;

    return Focus(
      autofocus: widget.autofocus,
      skipTraversal: true,
      onKeyEvent: _onKey,
      child: TableIslands(
        layout: _islands,
        child: LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= _wide;
        _isWide = wide;
        final panel = _panel(async, wide: wide);
        final open = {
          if (panelOpen) TableTool.initiative,
          if (_charactersOpen) TableTool.characters,
          if (_documentsOpen) TableTool.documents,
          if (_npcOpen) TableTool.npc,
          if (_imagesOpen) TableTool.images,
          if (_rollsOpen) TableTool.rolls,
        };
        return TableShortcutHints(
          hints: encounterShortcutHints(wide: wide),
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _CombatBar(
              encounter: encounter,
              idleTitle: widget.idleTitle,
              leading: widget.leading,
              // On a wide screen the wheel floats on the map instead.
              toggle: !wide,
              // On a wide screen the round, the turns and starting the fight
              // live in the window of the initiative.
              fightControls: !wide,
              panelOpen: panelOpen,
              onTogglePanel: () => setState(() => _panelOpen = !panelOpen),
              onPrevious: () => runTableAction(context, _controller.previousTurn),
              onNext: () => runTableAction(context, _controller.nextTurn),
              onStart: _start,
            ),
            Expanded(
              child: !wide
                  ? (panelOpen ? panel : widget.center)
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ..._sidePanel(_DockSide.left, encounter, panel: panel, open: open, maxWidth: constraints.maxWidth / 3),
                        Expanded(
                          child: ClipRect(
                            child: _floating(
                              encounter,
                              panel: panel,
                              open: open,
                            ),
                          ),
                        ),
                        ..._sidePanel(_DockSide.right, encounter, panel: panel, open: open, maxWidth: constraints.maxWidth / 3),
                        if (picked.isNotEmpty)
                          SizedBox(
                            key: const Key('encounter-dock'),
                            width: _sideWidth,
                            child: Material(
                              color: tokens.obsidian,
                              shape: Border(left: side),
                              child: _dock(picked),
                            ),
                          ),
                      ],
                    ),
            ),
          ],
        ),
        );
      },
        ),
      ),
    );
  }

  /// The window of [tool]: floating with [onMove] and [onResize], docked to a
  /// side panel without them.
  Widget _window(
    TableTool tool,
    Encounter? encounter, {
    required Widget panel,
    ValueChanged<Offset>? onMove,
    ValueChanged<Offset>? onResize,
  }) {
    final inFight = {if (encounter != null) for (final c in encounter.combatants) ?c.characterId};
    return FloatingPanel(
      key: Key(tool == TableTool.initiative ? 'encounter-panel' : 'floating-${tool.name}'),
      title: tool.label,
      icon: tool.icon,
      closeKey: Key('floating-${tool.name}-close'),
      pinKey: Key('floating-${tool.name}-pin'),
      helpKey: Key('floating-${tool.name}-help'),
      focused: _windowFocused && _frontOpen == tool,
      pinned: _docked.containsKey(tool),
      onPin: () => _togglePin(tool),
      onHelp: () => unawaited(showToolHelp(context, tool)),
      onClose: () => _closeTool(tool),
      onFocus: () {
        if (_frontOpen != tool || !_windowFocused) {
          setState(() {
            _front(tool);
            _windowFocused = true;
          });
        }
      },
      onMove: onMove,
      onResize: onResize,
      child: switch (tool) {
        TableTool.initiative => panel,
        TableTool.characters => CampaignCharactersList(
          campaignId: _campaignId,
          inFight: inFight,
          onAddToFight: (m) => _addMember(m.id),
        ),
        TableTool.documents => LibraryDocumentsPanel(
          campaignId: _campaignId,
          documentId: _documentId,
          onOpen: (id) => setState(() => _documentId = id),
        ),
        TableTool.npc => NpcGeneratorWindow(campaignId: _campaignId),
        TableTool.images => ProjectorImagesWindow(campaignId: _campaignId),
        TableTool.rolls => RollHistoryList(campaignId: _campaignId),
      },
    );
  }

  /// The side panel of [side] with its open docked windows, one above the
  /// other with a divider between them, and the divider of its width on
  /// the inner edge; nothing when none is open there.
  List<Widget> _sidePanel(
    _DockSide side,
    Encounter? encounter, {
    required Widget panel,
    required Set<TableTool> open,
    required double maxWidth,
  }) {
    final tools = [
      for (final tool in _dockOrder)
        if (_docked[tool] == side && open.contains(tool)) tool,
    ];
    if (tools.isEmpty) return const [];
    final width = _dockWidth[side]!
        .clamp(FloatingPanel.minSize.width, math.max(FloatingPanel.minSize.width, maxWidth))
        .toDouble();
    final edge = _DockDivider(
      key: Key('table-dock-${side.name}-width'),
      vertical: true,
      onDrag: (d) => _resizeDock(side, d, maxWidth),
    );
    final column = LayoutBuilder(
      builder: (context, constraints) {
        final heights = _dockHeights(tools, constraints.maxHeight);
        // Scrolls only when the panel is shorter than what its windows need.
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, tool) in tools.indexed) ...[
                if (i > 0)
                  _DockDivider(
                    key: Key('table-dock-divider-${tool.name}'),
                    vertical: false,
                    onDrag: (d) => _resizeDocked(tools, tools[i - 1], tool, d, heights),
                  ),
                SizedBox(height: heights[tool], child: _window(tool, encounter, panel: panel)),
              ],
            ],
          ),
        );
      },
    );
    return [
      SizedBox(
        key: Key('table-dock-${side.name}'),
        width: width,
        child: Material(
          color: context.tokens.obsidian,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (side == _DockSide.right) edge,
              Expanded(
                child: Padding(padding: const EdgeInsets.all(6), child: column),
              ),
              if (side == _DockSide.left) edge,
            ],
          ),
        ),
      ),
    ];
  }

  /// The map with the open tools floating over it, in [_order], and the
  /// bar of tools that opens them on the left edge, over everything.
  Widget _floating(
    Encounter? encounter, {
    required Widget panel,
    required Set<TableTool> open,
  }) => LayoutBuilder(
    builder: (context, constraints) {
      final area = constraints.biggest;
      _mapArea = area;
      return Stack(
        children: [
          Positioned.fill(
            // A click on the map takes the focus from the windows.
            child: Listener(
              onPointerDown: (_) {
                if (_windowFocused) setState(() => _windowFocused = false);
              },
              child: widget.center,
            ),
          ),
          for (final tool in _order)
            if (open.contains(tool) && !_docked.containsKey(tool))
              Builder(
                builder: (context) {
                  final rect = FloatingPanel.clamp(_rects[tool] ?? _defaultRect(tool, area), area);
                  _shown[tool] = rect;
                  void update(Rect next) {
                    setState(() {
                      _rects[tool] = FloatingPanel.clamp(next, area);
                      _front(tool);
                      _windowFocused = true;
                    });
                    _persist(tool);
                  }
                  return Positioned.fromRect(
                    key: ValueKey('floating-slot-${tool.name}'),
                    rect: rect,
                    child: _window(
                      tool,
                      encounter,
                      panel: panel,
                      // From what was stored last: several moves can arrive
                      // before the next frame.
                      onMove: (d) => update((_rects[tool] ?? rect).shift(d)),
                      onResize: (d) {
                        final r = _rects[tool] ?? rect;
                        update(Rect.fromLTWH(r.left, r.top, r.width + d.dx, r.height + d.dy));
                      },
                    ),
                  );
                },
              ),
          Positioned(
            left: _inset,
            bottom: _inset,
            child: ToolRail(
              tools: TableTool.values,
              open: open,
              onPick: _toggleTool,
              folded: _railFolded,
              onFold: (folded) => setState(() => _railFolded = folded),
              footer: _RailHelp(
                highlight: _helpHighlight,
                onPressed: () {
                  if (_helpHighlight) setState(() => _helpHighlight = false);
                  unawaited(
                    showTableShortcutSheet(context, shortcuts: widget.mapKeys ? tableShortcuts : const []),
                  );
                },
              ),
            ),
          ),
        ],
      );
    },
  );

  Widget _panel(AsyncValue<Encounter> async, {required bool wide}) => async.when(
    skipLoadingOnReload: true,
    loading: () => const Center(child: CircularProgressIndicator()),
    error: (error, _) => Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(describeTableError(error), textAlign: TextAlign.center),
            TextButton(
              onPressed: () => ref.invalidate(encounterControllerProvider(_campaignId)),
              child: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    ),
    data: (encounter) {
      final visible = [
        for (final c in encounter.combatants)
          if (_filter == null || c.attitude == _filter) c,
      ];
      return _InitiativeColumn(
        // In its floating window the header already says "Iniciativa".
        titled: !wide,
        turns: wide && !encounter.isEmpty
            ? _TurnStrip(
                encounter: encounter,
                onPrevious: () => runTableAction(context, _controller.previousTurn),
                onNext: () => runTableAction(context, _controller.nextTurn),
              )
            : null,
        encounter: encounter,
        visible: visible,
        selected: _selected,
        filter: _filter,
        onFilter: (a) => setState(() {
          _filter = a;
          _selected.removeWhere((id) => a != null && encounter.byId(id)?.attitude != a);
        }),
        onSelect: (c, mode) => _select(visible, c, mode, wide: wide),
        onRoll: () => _rollInitiative(encounter),
        onEnd: _end,
        onAddParty: () => runTableAction(context, _controller.addParty),
        onEditInitiative: _editInitiative,
        onAddCreature: _addCreature,
        onAddNpc: () => _addCharacter(encounter, npcs: true),
        onAddCharacter: () => _addCharacter(encounter, npcs: false),
      );
    },
  );

  /// The right side: the sheet of the selected combatant, or one "Cambio de
  /// vida" for several.
  Widget _dock(List<Combatant> picked) {
    final close = IconButton(
      key: const Key('encounter-dock-close'),
      tooltip: 'Cerrar la hoja',
      onPressed: () => setState(_selected.clear),
      icon: const Icon(Icons.close),
    );
    if (picked.length == 1) {
      final c = picked.single;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CombatantSheetHeader(
            combatant: c,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                OfflineAware(
                  builder: (context, canWrite) => IconButton(
                    key: Key('combatant-remove-${c.id}'),
                    tooltip: 'Sacar del combate',
                    onPressed: canWrite ? () => _remove(c) : null,
                    icon: const Icon(Icons.person_remove_outlined),
                  ),
                ),
                close,
              ],
            ),
          ),
          Expanded(
            child: CombatantSheetBody(
              campaignId: _campaignId,
              combatant: c,
              attitude: AttitudeSelector(campaignId: _campaignId, combatant: c),
            ),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${picked.length} combatientes',
                  key: const Key('multi-selection-names'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              close,
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
            children: [
              for (final c in picked)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                      Text(
                        [
                          '${c.hitPointsCurrent}/${c.hitPointsMax}',
                          if (c.temporaryHitPoints > 0) '+${c.temporaryHitPoints}',
                        ].join(' '),
                        key: Key('multi-hp-${c.id}'),
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.merge(AppTypography.numeric)
                            .copyWith(color: CombatantHpBar.isLow(c) ? context.tokens.bloodText : null),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              StoneCard(
                margin: EdgeInsets.zero,
                padding: const EdgeInsets.all(12),
                child: HitPointsChangeCard(
                  key: ValueKey('hp-card-${picked.map((c) => c.id).join()}'),
                  campaignId: _campaignId,
                  combatants: picked,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// "?" at the foot of the bar of tools: "Herramientas de la mesa". The first
/// time the DM opens the table on the computer it is marked, once.
class _RailHelp extends StatelessWidget {
  const _RailHelp({required this.highlight, required this.onPressed});

  final bool highlight;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Tooltip(
      message: 'Herramientas de la mesa · ?',
      child: Material(
        key: Key(highlight ? 'tool-rail-help-highlight' : 'tool-rail-help-plain'),
        color: highlight ? tokens.arcane.withValues(alpha: 0.3) : tokens.stoneRaised,
        shape: CircleBorder(
          side: highlight ? BorderSide(color: tokens.arcane, width: 2) : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: const Key('tool-rail-help'),
          onTap: onPressed,
          child: SizedBox.square(
            dimension: 40,
            child: Icon(Icons.help_outline, size: 22, color: highlight ? tokens.bone : tokens.boneMuted),
          ),
        ),
      ),
    );
  }
}

/// The bar of the fight: "Combate" in the middle, as the title of every
/// page; on the left the way back and (narrow) the initiative toggle; on the
/// right (narrow) the round, the turn and the turn buttons.
class _CombatBar extends StatelessWidget {
  const _CombatBar({
    required this.encounter,
    required this.idleTitle,
    required this.leading,
    required this.toggle,
    required this.fightControls,
    required this.panelOpen,
    required this.onTogglePanel,
    required this.onPrevious,
    required this.onNext,
    required this.onStart,
  });

  final Encounter? encounter;
  final String idleTitle;
  final Widget? leading;

  /// Whether the initiative toggle is on the left (narrow: on a wide screen
  /// the wheel on the map opens the initiative).
  final bool toggle;

  /// Whether the right side has the round, the turns and "Empezar combate".
  final bool fightControls;
  final bool panelOpen;
  final VoidCallback onTogglePanel;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onStart;

  static const height = 56.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final e = encounter;
    final fighting = e != null && !e.isEmpty;
    return Container(
      key: const Key('encounter-bar'),
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: theme.appBarTheme.backgroundColor ?? tokens.stone,
        border: Border(bottom: BorderSide(color: tokens.rune)),
      ),
      // As the app bars: the title centred, out of the way of both sides.
      child: NavigationToolbar(
        middleSpacing: 12,
        leading: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ?leading,
            // Nothing of the fight while nobody fights: "Empezar combate" opens it.
            if (toggle && (fighting || panelOpen))
              IconButton(
                key: const Key('encounter-toggle-panel'),
                tooltip: panelOpen ? 'Ocultar la iniciativa' : 'Mostrar la iniciativa',
                onPressed: onTogglePanel,
                icon: Icon(panelOpen ? Icons.menu_open : Icons.menu),
              ),
          ],
        ),
        middle: Text(
          fighting ? 'Combate' : idleTitle,
          key: const Key('encounter-title'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleLarge,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!fightControls)
              const SizedBox.shrink()
            else if (fighting) ...[
              _TurnPill(encounter: e),
              const SizedBox(width: 8),
              OfflineAware(
                builder: (context, canWrite) => IconButton(
                  key: const Key('encounter-previous'),
                  tooltip: 'Turno anterior (Mayús+T)',
                  onPressed: canWrite && e.activeCombatantId != null ? onPrevious : null,
                  icon: const Icon(Icons.skip_previous),
                ),
              ),
              OfflineAware(
                builder: (context, canWrite) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Tooltip(
                    message: e.activeCombatantId == null ? 'Primer turno (T)' : 'Siguiente turno (T)',
                    child: FilledButton(
                      key: const Key('encounter-next'),
                      onPressed: canWrite ? onNext : null,
                      child: Text(e.activeCombatantId == null ? 'Primer turno' : 'Siguiente turno'),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
            ] else if (e != null)
              OfflineAware(
                builder: (context, canWrite) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FilledButton.icon(
                    key: const Key('encounter-start'),
                    onPressed: canWrite ? onStart : null,
                    icon: const AppIcon(AppIcons.sword, size: 18),
                    label: const Text('Empezar combate'),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// "Ronda 3 · Turno de Jefe goblin" (the name in the gold of the turn);
/// before the first turn, how many initiatives are missing.
class _TurnPill extends StatelessWidget {
  const _TurnPill({required this.encounter});

  final Encounter encounter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final active = encounter.active;
    return Container(
      key: const Key('encounter-turn'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: tokens.stoneRaised,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: tokens.rune),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: 'Ronda ${encounter.round}'),
            if (active != null) ...[
              const TextSpan(text: ' · Turno de '),
              WidgetSpan(
                alignment: PlaceholderAlignment.baseline,
                baseline: TextBaseline.alphabetic,
                child: ReservedGold(
                  reason: GoldReason.turn,
                  child: Text(
                    active.name,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: tokens.oldGoldText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ] else
              TextSpan(
                text: switch (encounter.combatants.where((c) => c.initiative == null).length) {
                  0 => ' · Listos para el primer turno',
                  1 => ' · Falta 1 iniciativa',
                  final n => ' · Faltan $n iniciativas',
                },
              ),
          ],
        ),
        style: theme.textTheme.labelLarge?.merge(AppTypography.numeric),
      ),
    );
  }
}

/// On top of the floating initiative: the round and whose turn it is (or
/// how many initiatives are missing), then "Turno anterior" and "Primer
/// turno" / "Siguiente turno" (T and Shift+T do the same).
class _TurnStrip extends StatelessWidget {
  const _TurnStrip({required this.encounter, required this.onPrevious, required this.onNext});

  final Encounter encounter;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final started = encounter.activeCombatantId != null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: FittedBox(fit: BoxFit.scaleDown, child: _TurnPill(encounter: encounter)),
          ),
          const SizedBox(height: 8),
          OfflineAware(
            builder: (context, canWrite) => Row(
              children: [
                IconButton(
                  key: const Key('encounter-previous'),
                  tooltip: 'Turno anterior (Mayús+T)',
                  onPressed: canWrite && started ? onPrevious : null,
                  icon: const Icon(Icons.skip_previous),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Tooltip(
                    message: started ? 'Siguiente turno (T)' : 'Primer turno (T)',
                    child: FilledButton(
                      key: const Key('encounter-next'),
                      style: _addStyle,
                      onPressed: canWrite ? onNext : null,
                      child: Text(started ? 'Siguiente turno' : 'Primer turno'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The three "+" buttons share one size: the same padding and text.
final _addStyle = OutlinedButton.styleFrom(
  minimumSize: const Size(0, 40),
  padding: const EdgeInsets.symmetric(horizontal: 6),
);

/// The left column: "Iniciativa", the filter, the list, and the buttons to
/// add combatants.
class _InitiativeColumn extends StatelessWidget {
  const _InitiativeColumn({
    required this.titled,
    required this.turns,
    required this.encounter,
    required this.visible,
    required this.selected,
    required this.filter,
    required this.onFilter,
    required this.onSelect,
    required this.onRoll,
    required this.onEnd,
    required this.onAddParty,
    required this.onEditInitiative,
    required this.onAddCreature,
    required this.onAddNpc,
    required this.onAddCharacter,
  });

  final bool titled;

  /// The round and the turn buttons, on top (the floating window).
  final Widget? turns;
  final Encounter encounter;
  final List<Combatant> visible;
  final Set<String> selected;
  final Attitude? filter;
  final ValueChanged<Attitude?> onFilter;
  final void Function(Combatant, SelectMode) onSelect;
  final VoidCallback onRoll;
  final VoidCallback onEnd;
  final VoidCallback onAddParty;
  final ValueChanged<Combatant> onEditInitiative;
  final VoidCallback onAddCreature;
  final VoidCallback onAddNpc;
  final VoidCallback onAddCharacter;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (titled)
          const SectionHeader('Iniciativa', padding: EdgeInsets.fromLTRB(16, 12, 16, 8))
        else
          const SizedBox(height: 12),
        ?turns,
        if (!encounter.isEmpty) ...[
          OfflineAware(
            builder: (context, canWrite) => Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Tooltip(
                      message: 'Tira la de los monstruos y los PNJ (${titled ? 'I' : 'Mayús+I'}); '
                          'la de los jugadores se escribe en su fila',
                      child: FilledButton.tonal(
                        key: const Key('encounter-roll'),
                        style: tonalButtonStyle(context).merge(_addStyle),
                        onPressed: canWrite ? onRoll : null,
                        child: const Text('Tirar iniciativa', maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      key: const Key('encounter-end'),
                      style: _addStyle,
                      onPressed: canWrite ? onEnd : null,
                      child: const Text('Terminar combate', maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: AttitudeFilter(combatants: encounter.combatants, value: filter, onChanged: onFilter),
          ),
        ],
        Expanded(
          child: encounter.isEmpty
              ? EmptyState(
                  title: 'Nadie en combate',
                  icon: AppIcons.sword,
                  message: 'Empieza con el grupo y después suma los monstruos.',
                  actions: [
                    OfflineAware(
                      // In the floating window it is what starts the fight.
                      builder: (context, canWrite) => titled
                          ? FilledButton(
                              key: const Key('encounter-add-party'),
                              onPressed: canWrite ? onAddParty : null,
                              child: const Text('Sumar al grupo'),
                            )
                          : FilledButton.icon(
                              key: const Key('encounter-start'),
                              onPressed: canWrite ? onAddParty : null,
                              icon: const AppIcon(AppIcons.sword, size: 18),
                              label: const Text('Empezar combate'),
                            ),
                    ),
                  ],
                )
              : InitiativeList(
                  encounter: encounter,
                  combatants: visible,
                  selected: selected,
                  onSelect: onSelect,
                  onEditInitiative: onEditInitiative,
                ),
        ),
        const Divider(height: 1),
        OfflineAware(
          builder: (context, canWrite) => Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    key: const Key('encounter-add-creature'),
                    onPressed: canWrite ? onAddCreature : null,
                    style: _addStyle,
                    child: const Text('+ Monstruo', maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    key: const Key('encounter-add-npc'),
                    onPressed: canWrite ? onAddNpc : null,
                    style: _addStyle,
                    child: const Text('+ PNJ', maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    key: const Key('encounter-add-character'),
                    onPressed: canWrite ? onAddCharacter : null,
                    style: _addStyle,
                    child: const Text('+ Personaje', maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// The keys of the fight and (on a wide screen) of the windows of the tools,
/// for the sheet of "?" of the map table.
List<TableShortcutHint> encounterShortcutHints({required bool wide}) => [
  const TableShortcutHint(keyLabel: 'T', label: 'Siguiente turno (el primero, si aún no empezó)', group: 'Combate'),
  const TableShortcutHint(keyLabel: 'Mayús+T', label: 'Turno anterior', group: 'Combate'),
  TableShortcutHint(
    keyLabel: wide ? 'Mayús+I' : 'I',
    label: 'Tirar la iniciativa de los monstruos y los PNJ',
    group: 'Combate',
  ),
  TableShortcutHint(
    keyLabel: 'Esc',
    label: wide ? 'Cerrar la hoja abierta o la ventana en primer plano' : 'Cerrar la hoja abierta',
    group: 'Combate',
  ),
  if (wide)
    for (final tool in TableTool.values)
      TableShortcutHint(keyLabel: tool.keyLabel, label: 'Abrir o cerrar ${tool.label}', group: 'Ventanas de la mesa'),
  if (wide) ...const [
    TableShortcutHint(
      keyLabel: 'Chinche',
      label: 'Fijar la ventana en el panel al costado del mapa, debajo de las otras; otra vez, soltarla',
      group: 'Ventanas de la mesa',
    ),
    TableShortcutHint(
      keyLabel: 'Divisores',
      label: 'Cambiar el ancho del panel y el alto de cada ventana fijada',
      group: 'Ventanas de la mesa',
    ),
    TableShortcutHint(
      keyLabel: 'Memoria',
      label: 'Cada ventana recuerda dónde quedó, su tamaño y si estaba abierta',
      group: 'Ventanas de la mesa',
    ),
  ],
];

/// The side of the map a window is docked to.
enum _DockSide { left, right }

/// A divider of the side panels, dragged to resize: [vertical] between the
/// panel and the map (its width), horizontal between two docked windows.
class _DockDivider extends StatelessWidget {
  const _DockDivider({super.key, required this.vertical, required this.onDrag});

  final bool vertical;
  final ValueChanged<double> onDrag;

  static const thickness = 8.0;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final line = Container(
      width: vertical ? 1 : null,
      height: vertical ? null : 1,
      color: tokens.rune,
    );
    return MouseRegion(
      cursor: vertical ? SystemMouseCursors.resizeColumn : SystemMouseCursors.resizeRow,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragUpdate: vertical ? (d) => onDrag(d.delta.dx) : null,
        onVerticalDragUpdate: vertical ? null : (d) => onDrag(d.delta.dy),
        child: SizedBox(
          width: vertical ? thickness : null,
          height: vertical ? null : thickness,
          child: Center(child: line),
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/features/maps/ui/workbench/table_islands.dart';

import '../encounter_controller.dart';
import '../encounter_models.dart';
import 'dock_divider.dart';
import 'encounter_frame.dart';
import 'tool_rail.dart';

const frameHelpSeenKey = 'table.helpSeen';
const frameWideBreakpoint = 900.0;
const frameSideWidth = 360.0;
const Map<TableTool, double> frameNaturalHeight = {TableTool.npc: 340};

mixin FrameState on ConsumerState<EncounterFrame> {
  final Set<String> selected = {};
  Attitude? filter;
  String? anchor;
  bool? panelOverride;
  bool charactersOpen = false;
  bool documentsOpen = false;
  bool npcOpen = false;
  bool npcAvailable = false;
  bool imagesOpen = false;
  bool rollsOpen = false;
  bool initiativeOpen = false;
  String? documentId;
  final Map<TableTool, Rect> rects = {};
  final Set<TableTool> fixedHeight = {};
  final List<TableTool> order = [
    TableTool.initiative,
    TableTool.characters,
    TableTool.documents,
    TableTool.npc,
    TableTool.images,
    TableTool.rolls,
  ];
  bool railFolded = false;
  bool windowFocused = false;
  bool isWide = false;
  final islands = ValueNotifier(const TableIslandsLayout());
  final Map<TableTool, DockSide> docked = {};
  final List<TableTool> dockOrder = [];
  final Map<DockSide, double> dockWidth = {
    DockSide.left: frameSideWidth,
    DockSide.right: frameSideWidth,
  };
  final Map<TableTool, double> dockFlex = {};
  final Map<TableTool, double> dockHeight = {};
  final Map<TableTool, Rect> shown = {};
  Size mapArea = Size.zero;
  bool helpHighlight = false;

  String get campaignId => widget.campaignId;

  EncounterController get controller => ref.read(encounterControllerProvider(campaignId).notifier);

  String windowKey(TableTool tool) => 'table.$campaignId.window.${tool.name}';
  String get dockKey => 'table.$campaignId.dock';

  bool isOpen(TableTool tool) => switch (tool) {
    TableTool.initiative => initiativeOpen,
    TableTool.characters => charactersOpen,
    TableTool.documents => documentsOpen,
    TableTool.npc => npcOpen,
    TableTool.images => imagesOpen,
    TableTool.rolls => rollsOpen,
  };

  void setOpen(TableTool tool, bool open) {
    switch (tool) {
      case TableTool.initiative:
        panelOverride = open;
      case TableTool.characters:
        charactersOpen = open;
      case TableTool.documents:
        documentsOpen = open;
      case TableTool.npc:
        npcOpen = open;
      case TableTool.images:
        imagesOpen = open;
      case TableTool.rolls:
        rollsOpen = open;
    }
  }

  TableTool? get frontOpen {
    for (final tool in order.reversed) {
      if (isOpen(tool)) return tool;
    }
    return null;
  }

  void front(TableTool tool) {
    if (order.last == tool) return;
    order
      ..remove(tool)
      ..add(tool);
  }

  List<TableTool> get railTools => [
    for (final t in TableTool.values)
      if (t != TableTool.npc || npcAvailable) t,
  ];

  Set<TableTool> openTools({required bool panelOpen}) => {
    if (panelOpen) TableTool.initiative,
    if (charactersOpen) TableTool.characters,
    if (documentsOpen) TableTool.documents,
    if (npcOpen && npcAvailable) TableTool.npc,
    if (imagesOpen) TableTool.images,
    if (rollsOpen) TableTool.rolls,
  };
}

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/ui/floating_panel.dart';
import 'package:opentrpg_core/features/activity/roll_history.dart';
import 'package:opentrpg_core/features/library/ui/library_documents_panel.dart';
import 'package:opentrpg_core/features/maps/ui/workbench/table_shortcuts.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../encounter_models.dart';
import 'characters_window.dart';
import 'frame_keys.dart';
import 'frame_tools.dart';
import 'npc_generator_window.dart';
import 'projector_images_window.dart';
import 'rail_help_button.dart';
import 'tool_rail.dart';

mixin FrameWindows on FrameKeys {
  Widget buildWindow(
    TableTool tool,
    Encounter? encounter, {
    required Widget panel,
    ValueChanged<Offset>? onMove,
    ValueChanged<Offset>? onResize,
  }) {
    final inFight = {
      if (encounter != null)
        for (final c in encounter.combatants) ?c.characterId,
    };
    return FloatingPanel(
      key: Key(tool == TableTool.initiative ? 'encounter-panel' : 'floating-${tool.name}'),
      title: toolLabel(context.l5e, tool),
      icon: tool.icon,
      closeKey: Key('floating-${tool.name}-close'),
      pinKey: Key('floating-${tool.name}-pin'),
      helpKey: Key('floating-${tool.name}-help'),
      focused: windowFocused && frontOpen == tool,
      pinned: docked.containsKey(tool),
      onPin: () => togglePin(tool),
      onHelp: () => unawaited(showToolHelp(context, tool)),
      onClose: () => closeTool(tool),
      onFocus: () {
        if (frontOpen != tool || !windowFocused) {
          setState(() {
            front(tool);
            windowFocused = true;
          });
        }
      },
      onMove: onMove,
      onResize: onResize,
      child: switch (tool) {
        TableTool.initiative => panel,
        TableTool.characters => CampaignCharactersList(
          campaignId: campaignId,
          inFight: inFight,
          onAddToFight: (m) => addMember(m.id),
        ),
        TableTool.documents => LibraryDocumentsPanel(
          campaignId: campaignId,
          documentId: documentId,
          onOpen: (id) => setState(() => documentId = id),
        ),
        TableTool.npc => NpcGeneratorWindow(campaignId: campaignId),
        TableTool.images => ProjectorImagesWindow(campaignId: campaignId),
        TableTool.rolls => RollHistoryList(campaignId: campaignId),
      },
    );
  }

  Widget buildFloating(
    Encounter? encounter, {
    required Widget panel,
    required Set<TableTool> open,
  }) => LayoutBuilder(
    builder: (context, constraints) {
      final area = constraints.biggest;
      mapArea = area;
      return Stack(
        children: [
          Positioned.fill(
            child: Listener(
              onPointerDown: (_) {
                if (windowFocused) setState(() => windowFocused = false);
              },
              child: widget.center,
            ),
          ),
          for (final tool in order)
            if (open.contains(tool) && !docked.containsKey(tool))
              Builder(
                builder: (context) {
                  final rect = fillHeight(
                    tool,
                    FloatingPanel.clamp(rects[tool] ?? defaultRect(tool, area), area),
                    area,
                  );
                  shown[tool] = rect;
                  void update(Rect next) {
                    setState(() {
                      rects[tool] = FloatingPanel.clamp(next, area);
                      front(tool);
                      windowFocused = true;
                    });
                    persist(tool);
                  }

                  return Positioned.fromRect(
                    key: ValueKey('floating-slot-${tool.name}'),
                    rect: rect,
                    child: buildWindow(
                      tool,
                      encounter,
                      panel: panel,
                      onMove: (d) => update((rects[tool] ?? rect).shift(d)),
                      onResize: (d) {
                        final r = fillHeight(tool, rects[tool] ?? rect, area);
                        if (d.dy != 0) fixedHeight.add(tool);
                        update(Rect.fromLTWH(r.left, r.top, r.width + d.dx, r.height + d.dy));
                      },
                    ),
                  );
                },
              ),
          Positioned(
            left: frameInset,
            bottom: frameInset,
            child: ToolRail(
              tools: railTools,
              open: open,
              onPick: toggleTool,
              folded: railFolded,
              onFold: (folded) => setState(() => railFolded = folded),
              footer: RailHelpButton(
                highlight: helpHighlight,
                onPressed: () {
                  if (helpHighlight) setState(() => helpHighlight = false);
                  unawaited(
                    showTableShortcutSheet(
                      context,
                      shortcuts: widget.mapKeys ? tableShortcuts : const [],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      );
    },
  );
}

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/ui/floating_panel.dart';
import 'package:opentrpg_core/features/session/ui/session_feedback.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../encounter_controller.dart';
import '../encounter_models.dart';
import 'dock_divider.dart';
import 'encounter_dock.dart';
import 'frame_state.dart';
import 'frame_windows.dart';
import 'initiative_column.dart';
import 'tool_rail.dart';
import 'turn_strip.dart';

mixin FramePanels on FrameWindows {
  List<Widget> buildSidePanel(
    DockSide side,
    Encounter? encounter, {
    required Widget panel,
    required Set<TableTool> open,
    required double maxWidth,
  }) {
    final tools = [
      for (final tool in dockOrder)
        if (docked[tool] == side && open.contains(tool)) tool,
    ];
    if (tools.isEmpty) return const [];
    final width = dockWidth[side]!
        .clamp(FloatingPanel.minSize.width, math.max(FloatingPanel.minSize.width, maxWidth))
        .toDouble();
    final edge = DockDivider(
      key: Key('table-dock-${side.name}-width'),
      vertical: true,
      onDrag: (d) => resizeDock(side, d, maxWidth),
    );
    final column = LayoutBuilder(
      builder: (context, constraints) {
        final heights = dockHeights(tools, constraints.maxHeight);
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, tool) in tools.indexed) ...[
                if (i > 0)
                  DockDivider(
                    key: Key('table-dock-divider-${tool.name}'),
                    vertical: false,
                    onDrag: (d) => resizeDocked(tools, tools[i - 1], tool, d, heights),
                  ),
                SizedBox(
                  height: heights[tool],
                  child: buildWindow(tool, encounter, panel: panel),
                ),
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
              if (side == DockSide.right) edge,
              Expanded(
                child: Padding(padding: const EdgeInsets.all(6), child: column),
              ),
              if (side == DockSide.left) edge,
            ],
          ),
        ),
      ),
    ];
  }

  Widget buildPanel(AsyncValue<Encounter> async, {required bool wide}) => async.when(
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
              onPressed: () => ref.invalidate(encounterControllerProvider(campaignId)),
              child: Text(context.l5e.encounterRetry),
            ),
          ],
        ),
      ),
    ),
    data: (encounter) {
      final visible = [
        for (final c in encounter.combatants)
          if (filter == null || c.attitude == filter) c,
      ];
      return InitiativeColumn(
        titled: !wide,
        turns: wide && !encounter.isEmpty
            ? TurnStrip(
                encounter: encounter,
                onPrevious: () => runTableAction(context, controller.previousTurn),
                onNext: () => runTableAction(context, controller.nextTurn),
              )
            : null,
        encounter: encounter,
        visible: visible,
        selected: selected,
        filter: filter,
        onFilter: (a) => setState(() {
          filter = a;
          selected.removeWhere((id) => a != null && encounter.byId(id)?.attitude != a);
        }),
        onSelect: (c, mode) => selectCombatant(visible, c, mode, wide: wide),
        onRoll: () => rollInitiative(encounter),
        onEnd: endCombat,
        onAddParty: () => runTableAction(context, controller.addParty),
        onEditInitiative: editInitiativeOf,
        onAddCreature: addCreature,
        onAddNpc: () => addCharacter(encounter, npcs: true),
        onAddCharacter: () => addCharacter(encounter, npcs: false),
      );
    },
  );

  Widget buildWideRow(
    Encounter? encounter, {
    required Widget panel,
    required Set<TableTool> open,
    required double maxWidth,
  }) {
    final tokens = context.tokens;
    final picked = [
      if (encounter != null)
        for (final c in encounter.combatants)
          if (selected.contains(c.id)) c,
    ];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...buildSidePanel(
          DockSide.left,
          encounter,
          panel: panel,
          open: open,
          maxWidth: maxWidth / 3,
        ),
        Expanded(
          child: ClipRect(
            child: buildFloating(encounter, panel: panel, open: open),
          ),
        ),
        ...buildSidePanel(
          DockSide.right,
          encounter,
          panel: panel,
          open: open,
          maxWidth: maxWidth / 3,
        ),
        if (picked.isNotEmpty)
          SizedBox(
            key: const Key('encounter-dock'),
            width: frameSideWidth,
            child: Material(
              color: tokens.obsidian,
              shape: Border(left: BorderSide(color: tokens.rune)),
              child: EncounterDock(
                campaignId: campaignId,
                picked: picked,
                onClose: () => setState(selected.clear),
                onRemove: removeCombatant,
              ),
            ),
          ),
      ],
    );
  }
}

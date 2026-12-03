import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/storage/local_preferences.dart';
import 'package:opentrpg_core/features/desktop/data/desktop_workspace.dart';
import 'package:opentrpg_core/features/maps/ui/workbench/table_islands.dart';
import 'package:opentrpg_core/features/maps/ui/workbench/table_shortcuts.dart';
import 'package:opentrpg_core/features/session/ui/session_feedback.dart';

import '../../catalog/data/catalog_providers.dart';
import '../../l10n/dnd5e_l10n.dart';
import '../encounter_controller.dart';
import 'combat_bar.dart';
import 'encounter_shortcut_hints.dart';
import 'frame_actions.dart';
import 'frame_dock_layout.dart';
import 'frame_keys.dart';
import 'frame_panels.dart';
import 'frame_persistence.dart';
import 'frame_state.dart';
import 'frame_tools.dart';
import 'frame_windows.dart';

class EncounterFrame extends ConsumerStatefulWidget {
  const EncounterFrame({
    super.key,
    required this.campaignId,
    required this.center,
    this.leading,
    this.openPanel = false,
    this.idleTitle,
    this.autofocus = false,
    this.mapKeys = true,
  });

  final String campaignId;
  final Widget center;
  final Widget? leading;
  final bool openPanel;
  final String? idleTitle;
  final bool autofocus;
  final bool mapKeys;

  @override
  ConsumerState<EncounterFrame> createState() => _EncounterFrameState();
}

class _EncounterFrameState extends ConsumerState<EncounterFrame>
    with
        FrameState,
        FramePersistence,
        FrameTools,
        FrameDockLayout,
        FrameActions,
        FrameKeys,
        FrameWindows,
        FramePanels {
  @override
  void initState() {
    super.initState();
    islands.addListener(onIslands);
    restoreWindows();
    final prefs = ref.read(localPreferencesProvider);
    if (ref.read(desktopUiProvider) &&
        prefs != null &&
        !(prefs.getBool(frameHelpSeenKey) ?? false)) {
      helpHighlight = true;
      unawaited(prefs.setBool(frameHelpSeenKey, true));
    }
  }

  @override
  void dispose() {
    islands
      ..removeListener(onIslands)
      ..dispose();
    super.dispose();
  }

  void onIslands() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(encounterControllerProvider(campaignId));
    final encounter = async.value;
    final fighting = encounter != null && !encounter.isEmpty;
    final panelOpen = panelOverride ?? (widget.openPanel || fighting);
    if (encounter != null) {
      selected.removeWhere((id) => encounter.byId(id) == null);
      if (filter != null && !encounter.combatants.any((c) => c.attitude == filter)) filter = null;
    }
    initiativeOpen = panelOpen;
    npcAvailable = ref.watch(npcNamesAvailableProvider(campaignId));
    return Focus(
      autofocus: widget.autofocus,
      skipTraversal: true,
      onKeyEvent: onKey,
      child: TableIslands(
        layout: islands,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= frameWideBreakpoint;
            isWide = wide;
            final panel = buildPanel(async, wide: wide);
            return TableShortcutHints(
              hints: encounterShortcutHints(context.l5e, wide: wide, npc: npcAvailable),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CombatBar(
                    encounter: encounter,
                    idleTitle: widget.idleTitle,
                    leading: widget.leading,
                    toggle: !wide,
                    fightControls: !wide,
                    panelOpen: panelOpen,
                    onTogglePanel: () => setState(() => panelOverride = !panelOpen),
                    onPrevious: () => runTableAction(context, controller.previousTurn),
                    onNext: () => runTableAction(context, controller.nextTurn),
                    onStart: startCombat,
                  ),
                  Expanded(
                    child: !wide
                        ? (panelOpen ? panel : widget.center)
                        : buildWideRow(
                            encounter,
                            panel: panel,
                            open: openTools(panelOpen: panelOpen),
                            maxWidth: constraints.maxWidth,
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
}

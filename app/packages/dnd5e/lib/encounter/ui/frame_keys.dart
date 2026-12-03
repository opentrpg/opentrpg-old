import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:opentrpg_core/core/network/connectivity.dart';
import 'package:opentrpg_core/features/maps/ui/workbench/table_shortcuts.dart';
import 'package:opentrpg_core/features/session/ui/session_feedback.dart';

import '../encounter_controller.dart';
import 'frame_actions.dart';
import 'tool_rail.dart';

mixin FrameKeys on FrameActions {
  KeyEventResult onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final keys = HardwareKeyboard.instance;
    if (keys.isControlPressed || keys.isAltPressed || keys.isMetaPressed || textFieldHasFocus()) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.escape) {
      if (selected.isNotEmpty) {
        setState(selected.clear);
        return KeyEventResult.handled;
      }
      final front = frontOpen;
      if (isWide && windowFocused && front != null) {
        closeTool(front);
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }
    final tool = TableTool.ofKey(key);
    if (isWide && tool != null && railTools.contains(tool) && !keys.isShiftPressed) {
      toggleTool(tool);
      return KeyEventResult.handled;
    }
    if (key != LogicalKeyboardKey.keyT && key != LogicalKeyboardKey.keyI) {
      return KeyEventResult.ignored;
    }
    final encounter = ref.read(encounterControllerProvider(campaignId)).value;
    if (encounter == null || encounter.isEmpty || !ref.read(canWriteProvider)) {
      return KeyEventResult.ignored;
    }
    if (key == LogicalKeyboardKey.keyI) {
      unawaited(rollInitiative(encounter));
    } else if (!keys.isShiftPressed) {
      unawaited(runTableAction(context, controller.nextTurn));
    } else if (encounter.activeCombatantId != null) {
      unawaited(runTableAction(context, controller.previousTurn));
    }
    return KeyEventResult.handled;
  }
}

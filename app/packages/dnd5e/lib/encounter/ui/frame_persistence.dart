import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/storage/local_preferences.dart';

import 'dock_divider.dart';
import 'frame_state.dart';
import 'tool_rail.dart';

mixin FramePersistence on FrameState {
  void restoreWindows() {
    final prefs = ref.read(localPreferencesProvider);
    if (prefs == null) return;
    for (final tool in TableTool.values) {
      final raw = prefs.getString(windowKey(tool));
      if (raw == null) continue;
      try {
        final json = jsonDecode(raw) as Map<String, dynamic>;
        double? n(String k) => (json[k] as num?)?.toDouble();
        final (left, top, width, height) = (n('left'), n('top'), n('width'), n('height'));
        if (left != null && top != null && width != null && height != null) {
          rects[tool] = Rect.fromLTWH(left, top, width, height);
        }
        if (json['fixedHeight'] == true) fixedHeight.add(tool);
        if (DockSide.values.asNameMap()[json['dock']] case final side?) docked[tool] = side;
        if (n('flex') case final flex?) dockFlex[tool] = flex;
        if (n('dockHeight') case final height?) dockHeight[tool] = height;
        if (json['open'] is bool) {
          setOpen(tool, json['open'] as bool);
          if (json['open'] == true) front(tool);
        }
      } on Object {
        unawaited(prefs.remove(windowKey(tool)));
      }
    }
    try {
      final raw = prefs.getString(dockKey);
      final json = raw == null
          ? const <String, dynamic>{}
          : jsonDecode(raw) as Map<String, dynamic>;
      for (final side in DockSide.values) {
        if ((json[side.name] as num?)?.toDouble() case final width?) dockWidth[side] = width;
      }
      final names = TableTool.values.asNameMap();
      for (final name in (json['order'] as List<dynamic>? ?? const [])) {
        if (names[name] case final tool?
            when docked.containsKey(tool) && !dockOrder.contains(tool)) {
          dockOrder.add(tool);
        }
      }
    } on Object {
      unawaited(prefs.remove(dockKey));
    }
    for (final tool in docked.keys) {
      if (!dockOrder.contains(tool)) dockOrder.add(tool);
    }
    if (docked.values.toSet().length > 1) {
      final side = docked[TableTool.initiative] ?? DockSide.left;
      for (final tool in docked.keys.toList()) {
        docked[tool] = side;
        persist(tool);
      }
    }
  }

  void persist(TableTool tool) {
    final prefs = ref.read(localPreferencesProvider);
    if (prefs == null) return;
    final rect = rects[tool] ?? shown[tool];
    unawaited(
      prefs.setString(
        windowKey(tool),
        jsonEncode({
          if (rect != null) ...{
            'left': rect.left,
            'top': rect.top,
            'width': rect.width,
            'height': rect.height,
          },
          'open': isOpen(tool),
          if (fixedHeight.contains(tool)) 'fixedHeight': true,
          if (docked[tool] case final side?) 'dock': side.name,
          'flex': ?dockFlex[tool],
          'dockHeight': ?dockHeight[tool],
        }),
      ),
    );
  }

  void persistDock() {
    final prefs = ref.read(localPreferencesProvider);
    if (prefs == null) return;
    unawaited(
      prefs.setString(
        dockKey,
        jsonEncode({
          for (final MapEntry(:key, :value) in dockWidth.entries) key.name: value,
          'order': [for (final tool in dockOrder) tool.name],
        }),
      ),
    );
  }
}

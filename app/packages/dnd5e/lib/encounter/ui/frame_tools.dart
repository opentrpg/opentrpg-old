import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/ui/floating_panel.dart';

import 'dock_divider.dart';
import 'frame_persistence.dart';
import 'frame_state.dart';
import 'tool_rail.dart';

const frameInset = 16.0;
const frameRailWidth = ToolRail.buttonSize + 10;

mixin FrameTools on FramePersistence {
  void togglePin(TableTool tool) {
    setState(() {
      if (docked.remove(tool) != null) {
        dockOrder.remove(tool);
      } else {
        final rect = rects[tool] ?? shown[tool];
        if (rect != null) rects[tool] = rect;
        final center = rect?.center.dx ?? 0;
        docked[tool] =
            docked.values.firstOrNull ??
            (center <= mapArea.width / 2 ? DockSide.left : DockSide.right);
        dockOrder
          ..remove(tool)
          ..add(tool);
      }
      front(tool);
      windowFocused = true;
    });
    persist(tool);
    persistDock();
  }

  void resizeDock(DockSide side, double dx, double maxWidth) {
    setState(() {
      final width = dockWidth[side]! + (side == DockSide.left ? dx : -dx);
      dockWidth[side] = width
          .clamp(FloatingPanel.minSize.width, math.max(FloatingPanel.minSize.width, maxWidth))
          .toDouble();
    });
    persistDock();
  }

  void toggleTool(TableTool tool) {
    final wasOpen = isOpen(tool);
    setState(() {
      if (wasOpen && frontOpen == tool) {
        setOpen(tool, false);
        initiativeOpen = tool == TableTool.initiative ? false : initiativeOpen;
        windowFocused = false;
      } else {
        setOpen(tool, true);
        initiativeOpen = tool == TableTool.initiative || initiativeOpen;
        front(tool);
        windowFocused = true;
      }
    });
    if (isOpen(tool) != wasOpen) persist(tool);
  }

  void closeTool(TableTool tool) {
    setState(() {
      setOpen(tool, false);
      if (tool == TableTool.initiative) initiativeOpen = false;
      windowFocused = false;
    });
    persist(tool);
  }

  double freeBottom(Size area) =>
      math.max(FloatingPanel.minSize.height, (islands.value.tools?.top ?? area.height - 72) - 12);

  Rect fillHeight(TableTool tool, Rect rect, Size area) =>
      tool != TableTool.initiative || fixedHeight.contains(tool)
      ? rect
      : FloatingPanel.clamp(
          Rect.fromLTRB(
            rect.left,
            rect.top,
            rect.right,
            math.max(rect.top + FloatingPanel.minSize.height, freeBottom(area)),
          ),
          area,
        );

  Rect defaultRect(TableTool tool, Size area) {
    final layout = islands.value;
    const gap = 12.0;
    final bottom = freeBottom(area);
    final leftTop = (layout.maps?.bottom ?? 60) + gap;
    final rightTop = (layout.table?.bottom ?? 60) + gap;
    final left = frameInset + frameRailWidth + gap;
    double tall(double top) => math.max(FloatingPanel.minSize.height, bottom - top);
    return switch (tool) {
      TableTool.initiative => Rect.fromLTWH(left, leftTop, frameSideWidth, tall(leftTop)),
      TableTool.characters => Rect.fromLTWH(
        left + frameSideWidth + gap,
        leftTop,
        340,
        math.min(520, tall(leftTop)),
      ),
      TableTool.documents => Rect.fromLTWH(
        math.max(left, area.width - frameInset - 560),
        rightTop,
        560,
        tall(rightTop),
      ),
      TableTool.npc => Rect.fromLTWH(
        left + frameSideWidth + gap,
        leftTop,
        340,
        math.min(360, tall(leftTop)),
      ),
      TableTool.images => Rect.fromLTWH(
        math.max(left, area.width - frameInset - 420),
        rightTop,
        420,
        math.min(560, tall(rightTop)),
      ),
      TableTool.rolls => Rect.fromLTWH(left + frameSideWidth + gap, leftTop, 340, tall(leftTop)),
    };
  }
}

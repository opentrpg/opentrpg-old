import 'dart:math' as math;

import 'package:opentrpg_core/core/ui/floating_panel.dart';

import 'dock_divider.dart';
import 'frame_state.dart';
import 'frame_tools.dart';
import 'tool_rail.dart';

double minDockHeight(TableTool tool) => tool == TableTool.initiative ? 460 : 280;

mixin FrameDockLayout on FrameTools {
  Map<TableTool, double> dockHeights(List<TableTool> tools, double height) {
    final room = height - (tools.length - 1) * DockDivider.thickness;
    final lists = [
      for (final t in tools)
        if (!frameNaturalHeight.containsKey(t)) t,
    ];
    final result = <TableTool, double>{
      for (final t in tools)
        if (frameNaturalHeight.containsKey(t)) t: dockHeight[t] ?? frameNaturalHeight[t]!,
    };
    final fixed = result.values.fold<double>(0, (sum, h) => sum + h);
    if (lists.isEmpty) {
      result[tools.last] = math.max(result[tools.last]!, room - (fixed - result[tools.last]!));
      return result;
    }
    var left = math.max(0.0, room - fixed);
    var pending = [...lists];
    while (pending.isNotEmpty) {
      final total = pending.fold<double>(0, (sum, t) => sum + (dockFlex[t] ?? 1));
      final short = [
        for (final t in pending)
          if (left * (dockFlex[t] ?? 1) / total < minDockHeight(t)) t,
      ];
      if (short.isEmpty) {
        for (final t in pending) {
          result[t] = left * (dockFlex[t] ?? 1) / total;
        }
        break;
      }
      for (final t in short) {
        result[t] = minDockHeight(t);
        left = math.max(0, left - minDockHeight(t));
      }
      pending = [
        for (final t in pending)
          if (!short.contains(t)) t,
      ];
    }
    return result;
  }

  void resizeDocked(
    List<TableTool> tools,
    TableTool above,
    TableTool below,
    double dy,
    Map<TableTool, double> heights,
  ) {
    const minHeight = FloatingPanel.headerHeight + 60;
    setState(() {
      if (frameNaturalHeight.containsKey(above) || frameNaturalHeight.containsKey(below)) {
        final (tool, sign) = frameNaturalHeight.containsKey(above) ? (above, 1.0) : (below, -1.0);
        final height = heights[tool] ?? dockHeight[tool] ?? frameNaturalHeight[tool]!;
        dockHeight[tool] = math.max(minHeight, height + sign * dy);
        return;
      }
      final a = heights[above]!;
      final b = heights[below]!;
      final delta = dy.clamp(minDockHeight(above) - a, b - minDockHeight(below)).toDouble();
      for (final t in tools) {
        if (!frameNaturalHeight.containsKey(t)) dockFlex[t] = heights[t]!;
      }
      dockFlex[above] = a + delta;
      dockFlex[below] = b - delta;
    });
    for (final t in tools) {
      persist(t);
    }
  }
}

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/projector/table_projector.dart';
import '../../data/models.dart';
import 'fog_brush.dart';
import 'table_shortcuts.dart';
import 'table_sync.dart';

Map<TableCommand, VoidCallback?> workbenchCommands(
  WidgetRef ref, {
  required MapDetail? map,
  required FogBrush? brush,
  required MapTool tool,
  required TableSync sync,
  required ValueChanged<MapTool> onTool,
  required VoidCallback onViewAsPlayers,
  required VoidCallback onHelp,
}) {
  final projector = ref.read(tableProjectorProvider);
  final hasTable = ref.read(projectorOutputProvider) != null;
  final painting = brush != null && tool.paintsFog;
  return {
    TableCommand.move: () => onTool(MapTool.move),
    TableCommand.newPin: () => onTool(MapTool.pin),
    TableCommand.reveal: () => onTool(MapTool.reveal),
    TableCommand.cover: () => onTool(MapTool.cover),
    TableCommand.undo: brush != null && brush.canUndo ? brush.undo : null,
    TableCommand.brushSmaller: painting ? brush.shrink : null,
    TableCommand.brushBigger: painting ? brush.grow : null,
    TableCommand.viewAsPlayers: onViewAsPlayers,
    TableCommand.bringToTable: hasTable && map != null && brush != null
        ? () => unawaited(sync.bring(map, brush))
        : null,
    TableCommand.pauseTable: hasTable && projector.open
        ? () => unawaited(sync.run((table) => table.togglePause()))
        : null,
    TableCommand.help: onHelp,
  };
}

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/fog.dart';
import '../../data/models.dart';
import '../fog_rect_draft.dart';
import '../map_canvas.dart';
import '../map_pin_actions.dart';
import '../map_viewer_geometry.dart';
import 'brush_cursor.dart';
import 'fog_brush.dart';
import 'stage_frame.dart';
import 'workbench_strokes.dart';

class WorkbenchStage extends ConsumerStatefulWidget {
  const WorkbenchStage({
    super.key,
    required this.map,
    required this.brush,
    required this.fog,
    required this.canWrite,
    required this.tool,
    required this.viewAsPlayers,
    required this.campaignId,
    required this.transform,
    required this.frame,
    required this.keys,
    required this.onOpenMap,
  });

  final MapDetail map;
  final FogBrush brush;
  final MapFogImage? fog;
  final bool canWrite;
  final MapTool tool;
  final bool viewAsPlayers;
  final String campaignId;
  final TransformationController transform;
  final StageFrame frame;
  final FocusNode keys;
  final ValueChanged<String> onOpenMap;

  @override
  ConsumerState<WorkbenchStage> createState() => _WorkbenchStageState();
}

class _WorkbenchStageState extends ConsumerState<WorkbenchStage> {
  String? _draggingId;
  Offset _dragPosition = Offset.zero;
  Offset? _hover;
  final _strokes = WorkbenchStrokes();

  MapPinActions get _pins => MapPinActions(
    context: context,
    ref: ref,
    campaignId: widget.campaignId,
    mapId: widget.map.id,
    onOpenMap: widget.onOpenMap,
  );

  double get _scale => widget.transform.value.getMaxScaleOnAxis();

  @override
  void didUpdateWidget(WorkbenchStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.map.id != widget.map.id ||
        oldWidget.tool != widget.tool ||
        oldWidget.viewAsPlayers != widget.viewAsPlayers) {
      _draggingId = null;
      _hover = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tool = widget.tool;
    final isDm = !widget.viewAsPlayers;
    final painting = isDm && widget.canWrite && tool.paintsFog;
    return LayoutBuilder(
      builder: (context, constraints) {
        widget.frame.viewport = constraints.biggest;
        widget.frame.image = fitMapImage(constraints.biggest, widget.map.aspectRatio);
        final hover = _hover;
        return MouseRegion(
          cursor: painting
              ? SystemMouseCursors.precise
              : tool == MapTool.pin
              ? SystemMouseCursors.click
              : MouseCursor.defer,
          onHover: painting ? (event) => setState(() => _hover = event.localPosition) : null,
          onExit: (_) {
            if (_hover != null) setState(() => _hover = null);
          },
          child: Listener(
            onPointerDown: (_) => widget.keys.requestFocus(),
            onPointerMove: painting
                ? (event) => setState(() => _hover = event.localPosition)
                : null,
            child: Stack(
              children: [
                _viewer(painting, isDm),
                if (painting && hover != null && widget.brush.shape == FogShape.brush)
                  BrushCursor(hover: hover, brush: widget.brush, tool: tool),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _viewer(bool painting, bool isDm) {
    final map = widget.map;
    final brush = widget.brush;
    final mask = brush.mask;
    final viewport = widget.frame.viewport;
    final image = widget.frame.image;
    final opacity = isDm ? dmFogOpacity : 1.0;
    final canWrite = widget.canWrite;
    return InteractiveViewer(
      key: const Key('map-workbench-viewer'),
      transformationController: widget.transform,
      minScale: 1,
      maxScale: 8,
      panEnabled: !painting && _draggingId == null,
      scaleEnabled: _draggingId == null,
      child: SizedBox(
        width: viewport.width,
        height: viewport.height,
        child: Center(
          child: Listener(
            onPointerDown: painting
                ? (e) => _strokes.start(brush, e, image, _scale, widget.tool)
                : null,
            onPointerMove: painting
                ? (e) => _strokes.move(brush, e, image, _scale, widget.tool)
                : null,
            onPointerUp: painting ? (_) => _strokes.end(brush) : null,
            onPointerCancel: painting ? (_) => _strokes.end(brush) : null,
            child: MapCanvas(
              map: widget.viewAsPlayers ? mapAsPlayersSee(map, mask ?? widget.fog?.mask) : map,
              size: image,
              isDm: isDm,
              transform: widget.transform,
              fog: widget.fog,
              fogOverlay: mask == null
                  ? null
                  : FogMaskLayer(mask: mask, revision: brush.edits, opacity: opacity),
              fogOpacity: opacity,
              fogDraft: brush.draft == null ? null : FogRectDraft(rect: brush.draft!),
              draggingId: _draggingId,
              dragPosition: _dragPosition,
              pinsInteractive: !painting,
              onTapAt: isDm && canWrite && widget.tool == MapTool.pin
                  ? (x, y) => _pins.add(x, y)
                  : null,
              onTapPin: (pin) => _pins.show(pin, isDm: isDm),
              onDragStart: isDm && widget.tool == MapTool.move
                  ? (pin) => setState(() {
                      _draggingId = pin.id;
                      _dragPosition = Offset(pin.x, pin.y);
                    })
                  : null,
              onDragUpdate: (delta) => setState(() {
                _dragPosition = Offset(
                  (_dragPosition.dx + delta.dx / image.width).clamp(0.0, 1.0),
                  (_dragPosition.dy + delta.dy / image.height).clamp(0.0, 1.0),
                );
              }),
              onDragEnd: (pin) {
                final target = _dragPosition;
                setState(() => _draggingId = null);
                unawaited(_pins.move(pin, target));
              },
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/offline_widgets.dart';
import '../../../l10n/core_l10n.dart';
import '../data/fog.dart';
import '../data/models.dart';
import 'fog_bar.dart';
import 'fog_rect_draft.dart';
import 'map_canvas.dart';
import 'map_pin_actions.dart';
import 'map_viewer_geometry.dart';
import 'viewer_strokes.dart';
import 'workbench/fog_brush.dart';

class MapViewerBody extends ConsumerStatefulWidget {
  const MapViewerBody({
    super.key,
    required this.map,
    required this.campaignId,
    required this.transform,
    required this.brush,
    required this.fog,
    required this.isDm,
    required this.viewAsPlayers,
    required this.painting,
    required this.fogTool,
    required this.onFogTool,
    required this.onDone,
  });

  final MapDetail map;
  final String campaignId;
  final TransformationController transform;
  final FogBrush? brush;
  final MapFogImage? fog;
  final bool isDm;
  final bool viewAsPlayers;
  final bool painting;
  final MapTool fogTool;
  final ValueChanged<MapTool> onFogTool;
  final VoidCallback onDone;

  @override
  ConsumerState<MapViewerBody> createState() => _MapViewerBodyState();
}

class _MapViewerBodyState extends ConsumerState<MapViewerBody> {
  final _strokes = ViewerStrokes();
  String? _draggingId;
  Offset _dragPosition = Offset.zero;
  Size _image = Size.zero;

  MapPinActions get _pins => MapPinActions(
    context: context,
    ref: ref,
    campaignId: widget.campaignId,
    mapId: widget.map.id,
  );

  double get _scale => widget.transform.value.getMaxScaleOnAxis();

  @override
  void didUpdateWidget(MapViewerBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.painting != widget.painting || oldWidget.viewAsPlayers != widget.viewAsPlayers) {
      _draggingId = null;
      _strokes.reset();
    }
  }

  Future<void> _endDrag(MapPin pin) async {
    final target = _dragPosition;
    setState(() => _draggingId = null);
    await _pins.move(pin, target);
  }

  void _addAtCenter(Size viewport) {
    final center = widget.transform.toScene(Offset(viewport.width / 2, viewport.height / 2));
    final x = (center.dx - (viewport.width - _image.width) / 2) / _image.width;
    final y = (center.dy - (viewport.height - _image.height) / 2) / _image.height;
    _pins.add(x.clamp(0.0, 1.0), y.clamp(0.0, 1.0));
  }

  @override
  Widget build(BuildContext context) {
    final map = widget.map;
    final brush = widget.brush;
    final painting = widget.painting;
    return LayoutBuilder(
      builder: (context, constraints) {
        final viewport = constraints.biggest;
        final image = fitMapImage(viewport, map.aspectRatio);
        _image = image;
        final mask = brush?.mask;
        return Stack(
          children: [
            InteractiveViewer(
              transformationController: widget.transform,
              minScale: 1,
              maxScale: 8,
              panEnabled: _draggingId == null && !painting,
              scaleEnabled: _draggingId == null,
              child: SizedBox(
                width: viewport.width,
                height: viewport.height,
                child: Center(
                  child: Listener(
                    onPointerDown: painting
                        ? (e) => _strokes.start(
                            brush!,
                            e,
                            image: image,
                            scale: _scale,
                            tool: widget.fogTool,
                          )
                        : null,
                    onPointerMove: painting
                        ? (e) => _strokes.move(
                            brush!,
                            e,
                            image: image,
                            scale: _scale,
                            tool: widget.fogTool,
                          )
                        : null,
                    onPointerUp: painting ? (e) => _strokes.end(brush!, e) : null,
                    onPointerCancel: painting ? (e) => _strokes.end(brush!, e) : null,
                    child: _canvas(map, image, brush, mask),
                  ),
                ),
              ),
            ),
            if (painting)
              Positioned(
                left: 16,
                right: 16,
                bottom: 16,
                child: Center(
                  child: FogBar(
                    brush: brush!,
                    tool: widget.fogTool,
                    onTool: widget.onFogTool,
                    onDone: widget.onDone,
                  ),
                ),
              )
            else if (widget.isDm)
              Positioned(
                right: 16,
                bottom: 16,
                child: OfflineAwareFab(
                  fabKey: const Key('map-add-pin'),
                  onPressed: () => _addAtCenter(viewport),
                  icon: const Icon(Icons.add_location_alt_outlined),
                  label: Text(context.l10n.mapsViewerAddPin),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _canvas(MapDetail map, Size image, FogBrush? brush, FogMask? mask) {
    final isDm = widget.isDm;
    final fog = widget.fog;
    return MapCanvas(
      map: widget.viewAsPlayers ? mapAsPlayersSee(map, mask ?? fog?.mask) : map,
      size: image,
      isDm: isDm,
      fog: fog,
      fogOverlay: brush == null || mask == null || !isDm
          ? null
          : FogMaskLayer(mask: mask, revision: brush.edits, opacity: dmFogOpacity),
      fogOpacity: isDm ? dmFogOpacity : 1,
      fogDraft: brush?.draft == null ? null : FogRectDraft(rect: brush!.draft!),
      transform: widget.transform,
      draggingId: _draggingId,
      dragPosition: _dragPosition,
      pinsInteractive: !widget.painting,
      onLongPress: widget.painting ? null : (x, y) => _pins.add(x, y),
      onTapPin: (pin) => _pins.show(pin, isDm: isDm),
      onDragStart: widget.painting
          ? null
          : (pin) => setState(() {
              _draggingId = pin.id;
              _dragPosition = Offset(pin.x, pin.y);
            }),
      onDragUpdate: (delta) => setState(() {
        _dragPosition = Offset(
          (_dragPosition.dx + delta.dx / image.width).clamp(0.0, 1.0),
          (_dragPosition.dy + delta.dy / image.height).clamp(0.0, 1.0),
        );
      }),
      onDragEnd: _endDrag,
    );
  }
}

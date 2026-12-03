import 'package:flutter/gestures.dart' show kPrimaryButton;
import 'package:flutter/widgets.dart';

import 'workbench/fog_brush.dart';

class ViewerStrokes {
  Offset? _lastDab;
  final Set<int> _pointers = {};

  bool get active => _lastDab != null;

  void reset() => _lastDab = null;

  void start(
    FogBrush brush,
    PointerDownEvent event, {
    required Size image,
    required double scale,
    required MapTool tool,
  }) {
    _pointers.add(event.pointer);
    if (_pointers.length > 1) {
      end(brush);
      return;
    }
    if (event.buttons & kPrimaryButton == 0 || image.isEmpty) return;
    brush.beginStroke(tool);
    _lastDab = event.localPosition;
    brush.paintSegment(
      from: event.localPosition,
      to: event.localPosition,
      image: image,
      scale: scale,
      tool: tool,
    );
  }

  void move(
    FogBrush brush,
    PointerMoveEvent event, {
    required Size image,
    required double scale,
    required MapTool tool,
  }) {
    final from = _lastDab;
    if (from == null || _pointers.length > 1) return;
    brush.paintSegment(from: from, to: event.localPosition, image: image, scale: scale, tool: tool);
    _lastDab = event.localPosition;
  }

  void end(FogBrush brush, [PointerEvent? event]) {
    if (event != null) _pointers.remove(event.pointer);
    if (_lastDab == null) return;
    _lastDab = null;
    brush.endStroke();
  }
}

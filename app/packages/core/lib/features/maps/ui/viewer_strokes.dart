import 'package:flutter/gestures.dart' show kPrimaryButton;
import 'package:flutter/widgets.dart';

import 'workbench/fog_brush.dart';

class ViewerStrokes {
  Offset? _lastDab;
  Offset? _anchor;
  MapTool? _tool;
  final Set<int> _pointers = {};

  bool get active => _lastDab != null || _anchor != null;

  void reset() {
    _lastDab = null;
    _anchor = null;
  }

  void start(
    FogBrush brush,
    PointerDownEvent event, {
    required Size image,
    required double scale,
    required MapTool tool,
  }) {
    _pointers.add(event.pointer);
    if (_pointers.length > 1) {
      if (_anchor != null) {
        _anchor = null;
        brush.cancelRect();
      }
      end(brush);
      return;
    }
    if (event.buttons & kPrimaryButton == 0 || image.isEmpty) return;
    _tool = tool;
    if (brush.shape == FogShape.rectangle) {
      _anchor = event.localPosition;
      brush.dragRect(event.localPosition, event.localPosition, image);
      return;
    }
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
    if (_pointers.length > 1) return;
    if (_anchor case final anchor?) {
      brush.dragRect(anchor, event.localPosition, image);
      return;
    }
    final from = _lastDab;
    if (from == null) return;
    brush.paintSegment(from: from, to: event.localPosition, image: image, scale: scale, tool: tool);
    _lastDab = event.localPosition;
  }

  void end(FogBrush brush, [PointerEvent? event]) {
    if (event != null) _pointers.remove(event.pointer);
    final tool = _tool;
    if (_anchor != null && tool != null) {
      _anchor = null;
      brush.endRect(tool);
      return;
    }
    if (_lastDab == null) return;
    _lastDab = null;
    brush.endStroke();
  }
}

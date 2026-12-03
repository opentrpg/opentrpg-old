import 'package:flutter/gestures.dart' show kPrimaryButton;
import 'package:flutter/widgets.dart';

import 'fog_brush.dart';

class WorkbenchStrokes {
  Offset? _lastDab;
  Offset? _anchor;
  MapTool? _tool;

  void _dab(FogBrush brush, Offset local, Size image, double scale, MapTool tool) {
    brush.paintSegment(from: _lastDab ?? local, to: local, image: image, scale: scale, tool: tool);
    _lastDab = local;
  }

  void start(FogBrush brush, PointerDownEvent event, Size image, double scale, MapTool tool) {
    if (event.buttons & kPrimaryButton == 0 || image.isEmpty) return;
    _tool = tool;
    if (brush.shape == FogShape.rectangle) {
      _anchor = event.localPosition;
      brush.dragRect(event.localPosition, event.localPosition, image);
      return;
    }
    brush.beginStroke(tool);
    _lastDab = null;
    _dab(brush, event.localPosition, image, scale, tool);
  }

  void move(FogBrush brush, PointerMoveEvent event, Size image, double scale, MapTool tool) {
    if (event.buttons & kPrimaryButton == 0) return;
    if (_anchor case final anchor?) {
      brush.dragRect(anchor, event.localPosition, image);
      return;
    }
    _dab(brush, event.localPosition, image, scale, tool);
  }

  void end(FogBrush brush) {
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

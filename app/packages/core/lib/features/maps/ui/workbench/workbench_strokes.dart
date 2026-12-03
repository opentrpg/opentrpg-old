import 'package:flutter/gestures.dart' show kPrimaryButton;
import 'package:flutter/widgets.dart';

import 'fog_brush.dart';

class WorkbenchStrokes {
  Offset? _lastDab;

  void _dab(FogBrush brush, Offset local, Size image, double scale, MapTool tool) {
    brush.paintSegment(from: _lastDab ?? local, to: local, image: image, scale: scale, tool: tool);
    _lastDab = local;
  }

  void start(FogBrush brush, PointerDownEvent event, Size image, double scale, MapTool tool) {
    if (event.buttons & kPrimaryButton == 0 || image.isEmpty) return;
    brush.beginStroke(tool);
    _lastDab = null;
    _dab(brush, event.localPosition, image, scale, tool);
  }

  void move(FogBrush brush, PointerMoveEvent event, Size image, double scale, MapTool tool) {
    if (event.buttons & kPrimaryButton == 0) return;
    _dab(brush, event.localPosition, image, scale, tool);
  }

  void end(FogBrush brush) {
    if (_lastDab == null) return;
    _lastDab = null;
    brush.endStroke();
  }
}

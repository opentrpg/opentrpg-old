part of 'fog_brush.dart';

extension FogBrushShapes on FogBrush {
  void grow() => _resize(1);

  void shrink() => _resize(-1);

  void _resize(int step) {
    final next = (_sizeIndex + step).clamp(0, FogBrush.sizes.length - 1);
    if (next == _sizeIndex) return;
    _sizeIndex = next;
    notifyListeners();
  }

  void selectShape(FogShape shape) {
    if (shape == _shape) return;
    _shape = shape;
    _draft = null;
    notifyListeners();
  }

  void dragRect(Offset from, Offset to, Size image) {
    if (image.isEmpty) return;
    Offset relative(Offset p) =>
        Offset((p.dx / image.width).clamp(0.0, 1.0), (p.dy / image.height).clamp(0.0, 1.0));
    _draft = Rect.fromPoints(relative(from), relative(to));
    notifyListeners();
  }

  void cancelRect() {
    if (_draft == null) return;
    _draft = null;
    notifyListeners();
  }

  void endRect(MapTool tool) {
    final rect = _draft;
    _draft = null;
    if (rect == null || rect.width <= 0 || rect.height <= 0) {
      notifyListeners();
      return;
    }
    beginStroke(tool);
    final mask = _mask!;
    mask.fillRect(
      rect.left * mask.width,
      rect.top * mask.height,
      rect.right * mask.width,
      rect.bottom * mask.height,
      tool == MapTool.reveal ? FogMask.revealed : FogMask.covered,
    );
    _changed();
    endStroke();
  }

  void coverAll() {
    beginStroke(MapTool.cover);
    _mask!.fill(FogMask.covered);
    _changed();
    endStroke();
  }
}

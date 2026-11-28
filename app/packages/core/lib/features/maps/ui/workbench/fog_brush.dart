import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show Offset, Size;

import 'package:flutter/foundation.dart';

import '../../data/fog.dart';
import '../../data/maps_repository.dart';

/// The tools of the map table, in the order of their island.
enum MapTool {
  move('Mover'),
  pin('Nuevo punto'),
  reveal('Revelar'),
  cover('Cubrir');

  const MapTool(this.label);

  final String label;

  bool get paintsFog => this == reveal || this == cover;
}

/// Where the fog edits are: what [FogBrush.status] tells the DM.
enum FogSaveStatus { idle, pending, saving, saved }

/// The fog brush of one map: the DM paints the mask in memory ("Revelar"
/// clears, "Cubrir" covers), undoes strokes and the mask is saved on its own
/// a moment after each stroke with `PUT /maps/{id}/fog` and `If-Match` on the
/// revision it started from (ADR 0011). A 412 means someone else changed the
/// fog: [onConflict] reloads it and the local edits are dropped.
class FogBrush extends ChangeNotifier {
  FogBrush({
    required this.mapId,
    required this.aspectRatio,
    required this.repository,
    this.onConflict,
    this.onError,
    this.onSaved,
    this.saveDelay = const Duration(milliseconds: 600),
  });

  final String mapId;

  /// Width over height of the map: a new mask has the same proportion.
  final double aspectRatio;
  final MapsRepository repository;
  final VoidCallback? onConflict;
  final ValueChanged<Object>? onError;

  /// The new revision after each save.
  final ValueChanged<int>? onSaved;
  final Duration saveDelay;

  /// Longest side of a new mask, in pixels.
  static const newMaskSide = 1024;

  /// Brush diameters on screen, in logical pixels; `[` and `]` step through.
  static const sizes = [16.0, 24.0, 32.0, 48.0, 64.0, 96.0, 128.0, 192.0, 256.0];

  /// Strokes kept for "Deshacer".
  static const undoDepth = 30;

  FogMask? _mask;
  int? _version;
  final List<Uint8List> _undo = [];
  bool _dirty = false;
  bool _saving = false;
  bool _saved = false;
  Timer? _timer;
  int _sizeIndex = 3;
  int _edits = 0;

  /// The mask as painted so far, or null while the map has no fog.
  FogMask? get mask => _mask;

  /// Revision of the fog on the server the edits start from (null: none).
  int? get version => _version;

  /// Grows with every stroke and undo: part of what the table shows.
  int get edits => _edits;

  double get size => sizes[_sizeIndex];

  bool get canUndo => _undo.isNotEmpty;

  FogSaveStatus get status => _saving
      ? FogSaveStatus.saving
      : _dirty
      ? FogSaveStatus.pending
      : _saved
      ? FogSaveStatus.saved
      : FogSaveStatus.idle;

  /// Adopts the fog downloaded from the server at [version], unless there
  /// are edits of this device on the way (they win until saved) or it is the
  /// revision already shown.
  void load(MapFogImage? fog, int? version) {
    if (_dirty || _saving) return;
    if (_mask != null && version == _version) return;
    // An older revision than the one just saved (the map is reloading).
    if (version != null && _version != null && version < _version!) return;
    _mask = fog?.mask?.copy();
    _version = version;
    _undo.clear();
    _edits++;
    notifyListeners();
  }

  /// Drops the local edits (after a conflict): the next [load] wins.
  void reset() {
    _timer?.cancel();
    _mask = null;
    _version = null;
    _dirty = false;
    _saved = false;
    _undo.clear();
    _edits++;
    notifyListeners();
  }

  void grow() => _resize(1);

  void shrink() => _resize(-1);

  void _resize(int step) {
    final next = (_sizeIndex + step).clamp(0, sizes.length - 1);
    if (next == _sizeIndex) return;
    _sizeIndex = next;
    notifyListeners();
  }

  /// Starts a stroke of [tool]: the mask before it is kept for undo. A map
  /// without fog starts covered when revealing and clear when covering.
  void beginStroke(MapTool tool) {
    assert(tool.paintsFog);
    final mask = _mask ??= FogMask.filled(
      newMaskSide,
      aspectRatio,
      tool == MapTool.reveal ? FogMask.covered : FogMask.revealed,
    );
    _undo.add(mask.snapshot());
    if (_undo.length > undoDepth) _undo.removeAt(0);
    _timer?.cancel();
  }

  /// Paints a dab of [tool] at [point] (relative to the map, 0..1) with a
  /// [radius] relative to the map's width.
  void paint(Offset point, double radius, MapTool tool) {
    final mask = _mask;
    if (mask == null) return;
    mask.paintCircle(
      point.dx * mask.width,
      point.dy * mask.height,
      radius * mask.width,
      tool == MapTool.reveal ? FogMask.revealed : FogMask.covered,
    );
    _dirty = true;
    _saved = false;
    _edits++;
    notifyListeners();
  }

  /// Paints the part of a stroke of [tool] from [from] to [to], in the
  /// coordinates of the map drawn at [image] and zoomed by [scale]: dabs
  /// close enough to leave no gaps when the pointer moves fast, as wide on
  /// screen as [size].
  void paintSegment({
    required Offset from,
    required Offset to,
    required Size image,
    required double scale,
    required MapTool tool,
  }) {
    if (image.isEmpty) return;
    final radius = size / 2 / scale / image.width;
    final step = math.max(1.0, size / 4 / scale);
    final count = math.max(1, ((to - from).distance / step).ceil());
    for (var i = 1; i <= count; i++) {
      final point = Offset.lerp(from, to, i / count)!;
      paint(Offset(point.dx / image.width, point.dy / image.height), radius, tool);
    }
  }

  /// Ends a stroke: it is saved after [saveDelay] unless another begins.
  void endStroke() => _schedule();

  void undo() {
    final mask = _mask;
    if (mask == null || _undo.isEmpty) return;
    mask.restore(_undo.removeLast());
    _dirty = true;
    _saved = false;
    _edits++;
    notifyListeners();
    _schedule();
  }

  void _schedule() {
    _timer?.cancel();
    if (_dirty) _timer = Timer(saveDelay, () => unawaited(save()));
  }

  /// Sends the mask now, with `If-Match` on the revision it started from.
  Future<void> save() async {
    _timer?.cancel();
    final mask = _mask;
    if (!_dirty || _saving || mask == null) return;
    _saving = true;
    _dirty = false;
    notifyListeners();
    var retry = true;
    try {
      final version = _version;
      _version = await repository.putFog(
        mapId,
        mask.encodePng(),
        ifMatch: version == null ? null : MapsRepository.fogETag(version),
      );
      _saved = true;
      onSaved?.call(_version!);
    } on FogConflictException {
      _saving = false;
      reset();
      onConflict?.call();
      return;
    } catch (error) {
      // Kept for the next attempt (the next stroke or "Deshacer").
      _dirty = true;
      retry = false;
      onError?.call(error);
    } finally {
      _saving = false;
    }
    notifyListeners();
    if (_dirty && retry) _schedule();
  }

  bool _disposed = false;

  @override
  void notifyListeners() {
    // A save may end after the map was closed.
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}

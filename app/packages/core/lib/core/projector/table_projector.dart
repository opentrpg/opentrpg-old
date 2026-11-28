import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A pin as the table (TV or projector) shows it: only what the players may
/// see, with no ids, notes or links.
class TableScenePin {
  const TableScenePin({
    required this.x,
    required this.y,
    required this.title,
    required this.icon,
    this.color,
    this.labelOffsetX,
    this.labelOffsetY,
  });

  factory TableScenePin.fromMap(Map<Object?, Object?> map) => TableScenePin(
    x: (map['x'] as num).toDouble(),
    y: (map['y'] as num).toDouble(),
    title: map['title'] as String? ?? '',
    icon: map['icon'] as String? ?? '',
    color: map['color'] as String?,
    labelOffsetX: (map['labelOffsetX'] as num?)?.toDouble(),
    labelOffsetY: (map['labelOffsetY'] as num?)?.toDouble(),
  );

  /// Position relative to the map (0..1), as pins are stored.
  final double x;
  final double y;
  final String title;

  /// Name of the pin icon (`PinIcon.apiValue`).
  final String icon;

  /// `#RRGGBB`, or null for the action colour of the set.
  final String? color;
  final double? labelOffsetX;
  final double? labelOffsetY;

  Map<String, Object?> toMap() => {
    'x': x,
    'y': y,
    'title': title,
    'icon': icon,
    'color': color,
    'labelOffsetX': labelOffsetX,
    'labelOffsetY': labelOffsetY,
  };
}

/// What the DM brings to the table with "Llevar a la mesa": a snapshot of a
/// map as the players see it, self-contained so the projector needs neither
/// the network nor the session (the image and the fog travel as bytes).
class TableScene {
  const TableScene({
    required this.mapId,
    required this.mapName,
    required this.aspectRatio,
    required this.image,
    required this.view,
    required this.signature,
    this.fog,
    this.pins = const [],
  });

  factory TableScene.fromMap(Map<Object?, Object?> map) {
    final view = (map['view'] as List).cast<num>();
    return TableScene(
      mapId: map['mapId'] as String,
      mapName: map['mapName'] as String? ?? '',
      aspectRatio: (map['aspectRatio'] as num).toDouble(),
      image: map['image'] as Uint8List,
      fog: map['fog'] as Uint8List?,
      view: Rect.fromLTRB(
        view[0].toDouble(),
        view[1].toDouble(),
        view[2].toDouble(),
        view[3].toDouble(),
      ),
      pins: [
        for (final pin in (map['pins'] as List? ?? const []))
          TableScenePin.fromMap(pin as Map<Object?, Object?>),
      ],
      signature: map['signature'] as String? ?? '',
    );
  }

  final String mapId;
  final String mapName;

  /// Width over height of the map image.
  final double aspectRatio;

  /// The map image as stored on the server.
  final Uint8List image;

  /// The fog mask (8-bit grayscale PNG, ADR 0011), drawn opaque; null
  /// without fog.
  final Uint8List? fog;

  /// The part of the map the DM framed, relative to the map (0..1).
  final Rect view;
  final List<TableScenePin> pins;

  /// Identity of what the scene shows (map, fog edit, pins and framing):
  /// when the DM's view has the same one, the DM sees "En vivo en la mesa".
  final String signature;

  /// The same scene with the fog and pins of now (the map and the framing
  /// stay): the content of the map on the table changes live.
  TableScene withContent({required Uint8List? fog, required List<TableScenePin> pins, required String signature}) =>
      TableScene(
        mapId: mapId,
        mapName: mapName,
        aspectRatio: aspectRatio,
        image: image,
        view: view,
        signature: signature,
        fog: fog,
        pins: pins,
      );

  /// The same scene with another framing: the TV follows the DM's zoom and
  /// pan while the map is live.
  TableScene withView(Rect view) => TableScene(
    mapId: mapId,
    mapName: mapName,
    aspectRatio: aspectRatio,
    image: image,
    view: view,
    signature: signature,
    fog: fog,
    pins: pins,
  );

  /// What [ProjectorOutput.refresh] sends: the fog and the pins, without the
  /// image.
  Map<String, Object?> contentMap() => {
    'fog': fog,
    'pins': [for (final pin in pins) pin.toMap()],
    'signature': signature,
  };

  Map<String, Object?> toMap() => {
    'mapId': mapId,
    'mapName': mapName,
    'aspectRatio': aspectRatio,
    'image': image,
    'fog': fog,
    'view': [view.left, view.top, view.right, view.bottom],
    'pins': [for (final pin in pins) pin.toMap()],
    'signature': signature,
  };
}

/// Where the table is drawn: the desktop host opens a second window for the
/// TV or the projector. The core only talks to it through this interface.
abstract interface class ProjectorOutput {
  /// Opens the table showing its waiting screen (never a map by itself).
  Future<void> open();

  /// Shows [scene] on the table.
  Future<void> show(TableScene scene);

  /// Updates the fog and the pins of the scene on the table ([scene] is the
  /// same map and framing with new content), without sending the image again.
  Future<void> refresh(TableScene scene);

  /// Moves the framing of the scene on the table ([view], relative to the
  /// map), without sending anything else.
  Future<void> reframe(Rect view);

  /// Covers the table with the waiting screen, or uncovers it again.
  Future<void> pause(bool paused);

  Future<void> close();

  /// Fires when the table is closed from outside (its window was closed).
  Stream<void> get closed;
}

/// The table of this device, or null when it has none (phones and tablets):
/// the map then offers no "Llevar a la mesa". Overridden by the desktop host.
final projectorOutputProvider = Provider<ProjectorOutput?>((ref) => null);

/// What the table shows right now.
class TableProjectorState {
  const TableProjectorState({this.open = false, this.live, this.paused = false});

  /// Whether the table window is open.
  final bool open;

  /// The last scene brought with "Llevar a la mesa", or null: the table
  /// shows its waiting screen.
  final TableScene? live;

  /// Paused (`B`): the waiting screen covers [live] until it is resumed.
  final bool paused;

  /// Whether the table shows [signature] right now.
  bool shows(String signature) => open && !paused && live?.signature == signature;

  TableProjectorState copyWith({
    bool? open,
    TableScene? live,
    bool clearLive = false,
    bool? paused,
  }) => TableProjectorState(
    open: open ?? this.open,
    live: clearLive ? null : (live ?? this.live),
    paused: paused ?? this.paused,
  );
}

/// The table (TV or projector) of the DM. **No map reaches it without
/// [bringToTable]**: moving the camera or switching maps only change the DM's
/// window. Once a map is on the table, its content (fog and pins) follows the
/// DM's edits live ([refresh]) and its framing follows the DM's zoom and pan
/// ([reframe]). Opening
/// shows the waiting screen and [togglePause] covers the scene without
/// changing it.
class TableProjectorController extends Notifier<TableProjectorState> {
  StreamSubscription<void>? _closed;

  ProjectorOutput? get _output => ref.read(projectorOutputProvider);

  @override
  TableProjectorState build() {
    final output = ref.watch(projectorOutputProvider);
    unawaited(_closed?.cancel());
    _closed = output?.closed.listen((_) => state = const TableProjectorState());
    ref.onDispose(() => unawaited(_closed?.cancel()));
    return const TableProjectorState();
  }

  /// Whether this device has a table at all.
  bool get available => _output != null;

  /// Turns the table on with its waiting screen.
  Future<void> open() async {
    final output = _output;
    if (output == null || state.open) return;
    await output.open();
    state = const TableProjectorState(open: true);
  }

  /// "Llevar a la mesa": the only way a scene reaches the table. Opens it
  /// when it is off and lifts a pause.
  Future<void> bringToTable(TableScene scene) async {
    final output = _output;
    if (output == null) return;
    if (!state.open) await open();
    await output.show(scene);
    if (state.paused) await output.pause(false);
    state = TableProjectorState(open: true, live: scene);
  }

  /// The content of the map on the table changed (fog painted, a pin moved or
  /// shown): the TV follows it at once, with the framing the DM brought. A
  /// paused table keeps the new content for when it is resumed. Does nothing
  /// when the table shows another map.
  Future<void> refresh(TableScene scene) async {
    final output = _output;
    final live = state.live;
    if (output == null || !state.open || live == null || live.mapId != scene.mapId) return;
    await output.refresh(scene);
    state = state.copyWith(live: scene);
  }

  /// The DM zoomed or panned the map that is live on the table: the TV
  /// follows the framing at once. Does nothing when the table shows another
  /// map.
  Future<void> reframe(String mapId, Rect view) async {
    final output = _output;
    final live = state.live;
    if (output == null || !state.open || live == null || live.mapId != mapId || live.view == view) {
      return;
    }
    state = state.copyWith(live: live.withView(view));
    await output.reframe(view);
  }

  /// `B`: covers the table at once, or uncovers the same scene.
  Future<void> togglePause() async {
    final output = _output;
    if (output == null || !state.open) return;
    final paused = !state.paused;
    await output.pause(paused);
    state = state.copyWith(paused: paused);
  }

  Future<void> close() async {
    final output = _output;
    if (output == null || !state.open) return;
    await output.close();
    state = const TableProjectorState();
  }
}

final tableProjectorProvider = NotifierProvider<TableProjectorController, TableProjectorState>(
  TableProjectorController.new,
);

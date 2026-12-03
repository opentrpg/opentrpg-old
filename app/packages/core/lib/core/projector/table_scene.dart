import 'dart:typed_data';
import 'dart:ui' show Rect;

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

  final double x;
  final double y;
  final String title;

  final String icon;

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

  final double aspectRatio;

  final Uint8List image;

  final Uint8List? fog;

  final Rect view;
  final List<TableScenePin> pins;

  final String signature;

  TableScene withContent({
    required Uint8List? fog,
    required List<TableScenePin> pins,
    required String signature,
  }) => TableScene(
    mapId: mapId,
    mapName: mapName,
    aspectRatio: aspectRatio,
    image: image,
    view: view,
    signature: signature,
    fog: fog,
    pins: pins,
  );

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

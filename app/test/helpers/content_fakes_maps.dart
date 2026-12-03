import 'dart:typed_data';

import 'package:opentrpg_core/core/content/content_visibility.dart';
import 'package:opentrpg_core/features/maps/data/fog.dart';
import 'package:opentrpg_core/features/maps/data/maps_repository.dart';
import 'package:opentrpg_core/features/maps/data/models.dart';

import 'fakes.dart';

MapPin makePin({
  String id = 'p1',
  double x = 0.25,
  double y = 0.5,
  String title = 'Fortaleza',
  String? note,
  PinIcon icon = PinIcon.dungeon,
  ContentVisibility visibility = ContentVisibility.players,
  String? loreEntryId,
  double? labelOffsetX,
  double? labelOffsetY,
  String? linkedMapId,
}) => MapPin(
  id: id,
  mapId: 'm1',
  x: x,
  y: y,
  title: title,
  note: note,
  icon: icon,
  visibility: visibility,
  loreEntryId: loreEntryId,
  labelOffsetX: labelOffsetX,
  labelOffsetY: labelOffsetY,
  linkedMapId: linkedMapId,
);

MapDetail makeMap({
  String id = 'm1',
  String name = 'Costa de las Brumas',
  ContentVisibility visibility = ContentVisibility.players,
  List<MapPin> pins = const [],
  int? fogVersion,
}) => MapDetail(
  id: id,
  campaignId: 'c1',
  name: name,
  fileId: 'f-$id',
  url: '/api/v1/files/f-$id',
  widthPx: 2000,
  heightPx: 1000,
  visibility: visibility,
  fogVersion: fogVersion,
  pins: pins,
);

class FakeMapsRepository implements MapsRepository {
  FakeMapsRepository({
    List<MapDetail> maps = const [],
    this.isDm = false,
    Map<String, MapFogImage> fogs = const {},
  }) : maps = [...maps],
       fogs = {...fogs};

  final List<MapDetail> maps;
  final bool isDm;
  final Map<String, MapFogImage> fogs;

  final List<String> requested = [];
  final List<String> fogRequests = [];
  final List<({double x, double y, PinDraft draft})> createdPins = [];
  final List<({String pinId, double x, double y})> movedPins = [];
  final List<String> deletedPins = [];
  final List<({String name, String fileId, String visibility, bool startCovered})> created = [];

  MapDetail _visible(MapDetail m) => m.withPins([
    for (final p in m.pins)
      if (isDm || p.visibility == ContentVisibility.players) p,
  ]);

  @override
  Future<List<MapSummary>> list(String campaignId) async => [
    for (final m in maps)
      if (isDm || m.visibility == ContentVisibility.players) m,
  ];

  @override
  Future<MapFogImage?> getFog(String mapId) async {
    fogRequests.add(mapId);
    return fogs[mapId];
  }

  @override
  Future<MapDetail> get(String id) async {
    requested.add(id);
    final map = maps.firstWhere((m) => m.id == id, orElse: () => throw dioError(404));
    if (!isDm && map.visibility.isDmOnly) throw dioError(404);
    return _visible(map);
  }

  @override
  Future<MapPin> createPin(
    String mapId, {
    required double x,
    required double y,
    required PinDraft draft,
  }) async {
    createdPins.add((x: x, y: y, draft: draft));
    final pin = makePin(
      id: 'new${createdPins.length}',
      x: x,
      y: y,
      title: draft.title,
      note: draft.note,
      icon: draft.icon,
      visibility: draft.visibility,
    );
    final index = maps.indexWhere((m) => m.id == mapId);
    maps[index] = maps[index].withPins([...maps[index].pins, pin]);
    return pin;
  }

  @override
  Future<MapPin> movePin(String mapId, String pinId, {required double x, required double y}) async {
    movedPins.add((pinId: pinId, x: x, y: y));
    return makePin(id: pinId, x: x, y: y);
  }

  @override
  Future<void> deletePin(String mapId, String pinId) async => deletedPins.add(pinId);

  @override
  Future<MapPin> updatePin(String mapId, String pinId, PinDraft draft) =>
      throw UnimplementedError();

  @override
  Future<MapDetail> create(
    String campaignId, {
    required String name,
    required String fileId,
    required ContentVisibility visibility,
    bool startCovered = false,
  }) async {
    created.add((
      name: name,
      fileId: fileId,
      visibility: visibility.apiValue,
      startCovered: startCovered,
    ));
    final map = makeMap(id: 'new${created.length}', name: name, visibility: visibility);
    maps.add(map);
    return map;
  }

  @override
  Future<MapDetail> update(String id, {String? name, ContentVisibility? visibility}) async {
    final i = maps.indexWhere((m) => m.id == id);
    if (i < 0) throw dioError(404);
    final m = maps[i];
    maps[i] = MapDetail(
      id: m.id,
      campaignId: m.campaignId,
      name: name ?? m.name,
      fileId: m.fileId,
      url: m.url,
      widthPx: m.widthPx,
      heightPx: m.heightPx,
      visibility: visibility ?? m.visibility,
      sortOrder: m.sortOrder,
      fogVersion: m.fogVersion,
      pins: m.pins,
    );
    return _visible(maps[i]);
  }

  @override
  Future<void> delete(String id) => throw UnimplementedError();

  final List<({String mapId, Uint8List png, String? ifMatch})> fogPuts = [];

  bool conflictNextFog = false;

  @override
  Future<int> putFog(String mapId, Uint8List png, {String? ifMatch}) async {
    fogPuts.add((mapId: mapId, png: png, ifMatch: ifMatch));
    final index = maps.indexWhere((m) => m.id == mapId);
    final current = maps[index].fogVersion;
    if (conflictNextFog ||
        (ifMatch != null && current != null && ifMatch != MapsRepository.fogETag(current))) {
      conflictNextFog = false;
      throw const FogConflictException();
    }
    final version = (current ?? 0) + 1;
    maps[index] = maps[index].copyWithFogVersion(version);
    fogs[mapId] = MapFogImage(png, etag: MapsRepository.fogETag(version));
    return version;
  }
}

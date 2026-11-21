import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/content/content_visibility.dart';
import '../../../core/cache/cached_result.dart';
import '../../../core/files/file_disk_cache.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_error.dart';
import 'fog.dart';
import 'models.dart';

/// Map endpoints: `/campaigns/{id}/maps` and `/maps/{id}`.
class MapsRepository {
  MapsRepository(this._client, [this._fogCache]);

  final ApiClient _client;

  /// Last fog downloaded per map, with its ETag, to revalidate it and to show
  /// it without network.
  final FileDiskCache? _fogCache;

  static const _api = '/api/v1';

  Future<List<MapSummary>> list(String campaignId) async => (await _client.getCached(
    '$_api/campaigns/$campaignId/maps',
    parse: parseList(MapSummary.fromJson),
  )).data;

  /// Root of everything cached for the map [id].
  static String mapPath(String id) => '$_api/maps/$id';

  /// Creates a map from an image uploaded as `MapImage`.
  Future<MapDetail> create(
    String campaignId, {
    required String name,
    required String fileId,
    required ContentVisibility visibility,
  }) async {
    final response = await _client.dio.post<Map<String, dynamic>>(
      '$_api/campaigns/$campaignId/maps',
      data: {'name': name, 'fileId': fileId, 'visibility': visibility.apiValue},
    );
    return MapDetail.fromJson(response.data!);
  }

  Future<MapDetail> get(String id) async =>
      (await _client.getCached('$_api/maps/$id', parse: parseObject(MapDetail.fromJson))).data;

  /// Only the non-null fields are sent.
  Future<MapDetail> update(String id, {String? name, ContentVisibility? visibility}) async {
    final response = await _client.dio.patch<Map<String, dynamic>>(
      '$_api/maps/$id',
      data: {'name': ?name, 'visibility': ?visibility?.apiValue},
    );
    return MapDetail.fromJson(response.data!);
  }

  Future<void> delete(String id) async {
    await _client.dio.delete<void>('$_api/maps/$id');
  }

  /// The fog of war of the map, or null when it has none (404). Revalidated
  /// with `If-None-Match`; without network, the last copy downloaded.
  Future<MapFogImage?> getFog(String mapId) async {
    final path = '$_api/maps/$mapId/fog';
    final etagKey = '$path#etag';
    final cached = await _fogCache?.read(path);
    final cachedTag = await _fogCache?.read(etagKey);
    final hasCopy = cached != null && cached.isNotEmpty;
    final etag = hasCopy && cachedTag != null && cachedTag.isNotEmpty
        ? utf8.decode(cachedTag)
        : null;

    final Response<List<int>> response;
    try {
      response = await _client.dio.get<List<int>>(
        path,
        options: Options(
          responseType: ResponseType.bytes,
          headers: {'Accept': 'image/png', 'If-None-Match': ?etag},
          validateStatus: (status) => status == 200 || status == 304 || status == 404,
        ),
      );
    } on DioException catch (error) {
      if (hasCopy && isNetworkFailure(error)) return MapFogImage(cached, etag: etag);
      rethrow;
    }

    switch (response.statusCode) {
      case 304 when hasCopy:
        return MapFogImage(cached, etag: etag);
      case 404:
        await _fogCache?.write(path, Uint8List(0));
        return null;
    }
    final data = response.data ?? const <int>[];
    final bytes = data is Uint8List ? data : Uint8List.fromList(data);
    final newTag = response.headers.value('etag');
    await _fogCache?.write(path, bytes);
    await _fogCache?.write(etagKey, Uint8List.fromList(utf8.encode(newTag ?? '')));
    return MapFogImage(bytes, etag: newTag);
  }

  /// ETag of the fog at [version] (`If-Match` of [putFog]).
  static String fogETag(int version) => '"fog-$version"';

  /// Replaces the fog of the map with [png] (an 8-bit grayscale mask) and
  /// returns its new revision. With [ifMatch], the server only takes it if
  /// the fog is still at that revision: otherwise [FogConflictException]
  /// (412) and nothing changes. The copy kept for offline use is updated.
  Future<int> putFog(String mapId, Uint8List png, {String? ifMatch}) async {
    final path = '$_api/maps/$mapId/fog';
    final Response<Map<String, dynamic>> response;
    try {
      response = await _client.dio.put<Map<String, dynamic>>(
        path,
        data: Stream.fromIterable([png]),
        options: Options(
          contentType: 'image/png',
          headers: {Headers.contentLengthHeader: png.length, 'If-Match': ?ifMatch},
        ),
      );
    } on DioException catch (error) {
      if (error.response?.statusCode == 412) throw const FogConflictException();
      rethrow;
    }
    final version = (response.data?['fogVersion'] as num).toInt();
    await _fogCache?.write(path, png);
    await _fogCache?.write(
      '$path#etag',
      Uint8List.fromList(utf8.encode(response.headers.value('etag') ?? fogETag(version))),
    );
    return version;
  }

  Future<MapPin> createPin(
    String mapId, {
    required double x,
    required double y,
    required PinDraft draft,
  }) async {
    final response = await _client.dio.post<Map<String, dynamic>>(
      '$_api/maps/$mapId/pins',
      data: {'x': x, 'y': y, ...draft.toJson()},
    );
    return MapPin.fromJson(response.data!);
  }

  /// Moves a pin: only x and y are sent.
  Future<MapPin> movePin(String mapId, String pinId, {required double x, required double y}) async {
    final response = await _client.dio.patch<Map<String, dynamic>>(
      '$_api/maps/$mapId/pins/$pinId',
      data: {'x': x, 'y': y},
    );
    return MapPin.fromJson(response.data!);
  }

  Future<MapPin> updatePin(String mapId, String pinId, PinDraft draft) async {
    final response = await _client.dio.patch<Map<String, dynamic>>(
      '$_api/maps/$mapId/pins/$pinId',
      data: draft.toJson(),
    );
    return MapPin.fromJson(response.data!);
  }

  Future<void> deletePin(String mapId, String pinId) async {
    await _client.dio.delete<void>('$_api/maps/$mapId/pins/$pinId');
  }
}

/// The fog changed on the server since it was read (412 on `If-Match`).
class FogConflictException implements Exception {
  const FogConflictException();

  @override
  String toString() => 'FogConflictException';
}

final mapsRepositoryProvider = Provider<MapsRepository>(
  (ref) => MapsRepository(ref.watch(apiClientProvider), ref.watch(fileDiskCacheProvider)),
);

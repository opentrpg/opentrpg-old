import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/cache/cached_result.dart';
import 'package:opentrpg_core/core/network/api_client.dart';

import '../catalog/data/catalog_repository.dart';
import 'pack_sound_models.dart';

class PackSoundsRepository {
  PackSoundsRepository(this._client);

  final ApiClient _client;

  static const _root = CatalogRepository.rootPath;

  Future<List<PackSound>> sounds(String campaignId) async => (await _client.getCached(
    '$_root/sounds',
    query: {'campaignId': campaignId},
    parse: parseList(PackSound.fromJson),
  )).data;

  Future<List<EventSound>> eventSounds(String campaignId) async => (await _client.getCached(
    '$_root/event-sounds',
    query: {'campaignId': campaignId},
    parse: parseList(EventSound.fromJson),
  )).data;

  Future<SoundDownload> download(String index, {String? ifNoneMatch}) async {
    final response = await _client.dio.get<List<int>>(
      '$_root/sounds/${Uri.encodeComponent(index)}',
      options: Options(
        responseType: ResponseType.bytes,
        headers: {'Accept': 'audio/ogg', 'If-None-Match': ?_quoted(ifNoneMatch)},
        validateStatus: (status) => status == 200 || status == 304,
      ),
    );
    final tag = _unquoted(response.headers.value('etag')) ?? ifNoneMatch;
    if (response.statusCode == 304) return (sha256: tag, bytes: null);
    final data = response.data ?? const <int>[];
    return (sha256: tag, bytes: data is Uint8List ? data : Uint8List.fromList(data));
  }

  static String? _quoted(String? tag) => tag == null ? null : '"$tag"';

  static String? _unquoted(String? tag) {
    final value = tag?.replaceFirst('W/', '').replaceAll('"', '').trim();
    return value == null || value.isEmpty ? null : value;
  }
}

final packSoundsRepositoryProvider = Provider<PackSoundsRepository>(
  (ref) => PackSoundsRepository(ref.watch(apiClientProvider)),
);

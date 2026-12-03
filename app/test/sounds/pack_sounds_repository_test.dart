import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/network/api_client.dart';
import 'package:opentrpg_dnd5e/sounds/pack_sounds.dart';

import '../helpers/fakes.dart';
import '../helpers/pack_sound_fakes.dart';

class _SoundAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final etag = {
      'etag': ['"${sha('a')}"'],
    };
    if (options.headers['If-None-Match'] == '"${sha('a')}"') {
      return ResponseBody.fromBytes(const [], 304, headers: etag);
    }
    return ResponseBody.fromBytes(oggBytes(1), 200, headers: etag);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('sound bytes carry the sha256 of their ETag and answer 304 when unchanged', () async {
    final adapter = _SoundAdapter();
    final repository = PackSoundsRepository(
      ApiClient(
        baseUrl: testServerUrl,
        dio: Dio(BaseOptions(baseUrl: testServerUrl))..httpClientAdapter = adapter,
      ),
    );

    final fresh = await repository.download('echo bell');
    final same = await repository.download('echo bell', ifNoneMatch: sha('a'));

    expect(adapter.requests.first.path, '/api/v1/systems/dnd5e/catalog/sounds/echo%20bell');
    expect(fresh.sha256, sha('a'));
    expect(fresh.bytes, oggBytes(1));
    expect(same.sha256, sha('a'));
    expect(same.bytes, isNull);
  });
}

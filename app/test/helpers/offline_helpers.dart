import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/cache/response_cache.dart';
import 'package:opentrpg_core/core/files/file_disk_cache.dart';
import 'package:opentrpg_core/core/network/api_client.dart';
import 'package:opentrpg_core/core/network/connectivity.dart';

import 'fakes.dart';

class ScriptedAdapter implements HttpClientAdapter {
  bool offline = false;
  int status = 200;
  Object? body = const <String, dynamic>{};
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (offline) {
      throw DioException.connectionError(requestOptions: options, reason: 'no network');
    }
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Map<String, dynamic> offlineCampaignJson({String id = 'c1', String name = 'La Mina Perdida'}) => {
  'id': id,
  'name': name,
  'description': '',
  'ownerId': 'u1',
  'ownerDisplayName': 'Usuario Demo',
  'myRole': 'Owner',
  'memberCount': 2,
  'createdAt': '2026-01-01T00:00:00Z',
};

ApiClient offlineClient(
  ScriptedAdapter adapter,
  ResponseCache cache, {
  FreshnessReporter? onFreshness,
}) => ApiClient(
  baseUrl: testServerUrl,
  dio: Dio(BaseOptions(baseUrl: testServerUrl))..httpClientAdapter = adapter,
  cache: cache,
  onFreshness: onFreshness,
);

Future<void> offlineSettle() async {
  for (var i = 0; i < 5; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

class FakeDiskCache extends FileDiskCache {
  bool cleared = false;

  @override
  Future<void> clear() async => cleared = true;
}

class FixedSource implements ConnectivitySource {
  const FixedSource(this.connected);

  final bool connected;

  @override
  Future<NetworkInterfaces> current() async =>
      connected ? const NetworkInterfaces({NetworkKind.wifi}) : const NetworkInterfaces.none();

  @override
  Stream<NetworkInterfaces> get changes => const Stream.empty();
}

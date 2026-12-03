import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/auth/auth_controller.dart';
import 'package:opentrpg_core/core/auth/auth_state.dart';
import 'package:opentrpg_core/core/auth/token_storage.dart';
import 'package:opentrpg_core/core/cache/response_cache.dart';
import 'package:opentrpg_core/core/network/api_client.dart';
import 'package:opentrpg_core/core/storage/local_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes.dart';

class FakeAuthServer implements HttpClientAdapter {
  FakeAuthServer({this.valid = 'access-valid'});

  String valid;
  int refreshStatus = 200;
  bool refreshOffline = false;
  Duration lifetime = const Duration(minutes: 15);
  Object body = const <Object>[];
  int issued = 0;
  final List<RequestOptions> requests = [];

  int get refreshCalls => requests.where((r) => r.path == '/api/v1/auth/refresh').length;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (options.path == '/api/v1/auth/refresh') {
      if (refreshOffline) {
        throw DioException.connectionError(requestOptions: options, reason: 'no network');
      }
      if (refreshStatus != 200) return _json(const {'title': 'Invalid session'}, refreshStatus);
      issued++;
      valid = 'access-r$issued';
      return _json({
        'accessToken': valid,
        'accessTokenExpiresAt': DateTime.now().toUtc().add(lifetime).toIso8601String(),
        'refreshToken': 'refresh-r$issued',
        'user': makeUser().toJson(),
      }, 200);
    }
    if (options.headers['Authorization'] != 'Bearer $valid') return _json(const {}, 401);
    if (options.path == '/api/v1/auth/me') return _json(makeUser().toJson(), 200);
    return _json(body, 200);
  }

  ResponseBody _json(Object data, int status) => ResponseBody.fromString(
    jsonEncode(data),
    status,
    headers: {
      Headers.contentTypeHeader: ['application/json'],
    },
  );

  @override
  void close({bool force = false}) {}
}

Future<ProviderContainer> authServerContainer(
  FakeAuthServer server,
  FakeTokenStorage storage, {
  ResponseCache? cache,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      fakeServerConfigOverride(),
      tokenStorageProvider.overrideWithValue(storage),
      localPreferencesProvider.overrideWithValue(prefs),
      responseCacheProvider.overrideWithValue(cache ?? InMemoryResponseCache()),
    ],
  );
  container.read(apiClientProvider).dio.httpClientAdapter = server;
  container.listen(authControllerProvider, (_, _) {});
  for (var i = 0; i < 200 && container.read(authControllerProvider) is AuthUnknown; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 1));
  }
  return container;
}

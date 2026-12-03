import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/auth/auth_interceptor.dart';
import 'package:opentrpg_core/core/auth/auth_repository.dart';
import 'package:opentrpg_core/core/auth/auth_response.dart';
import 'package:opentrpg_core/core/auth/session_renewal.dart';

import 'helpers/fakes.dart';

class _FakeAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final authorized = options.headers['Authorization'] == 'Bearer access-new';
    final isLogin = options.path == '/api/v1/auth/login';
    return ResponseBody.fromString(
      jsonEncode({'ok': authorized}),
      authorized && !isLogin ? 200 : 401,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late FakeTokenStorage storage;
  late _FakeAdapter adapter;
  late Dio dio;
  late int refreshCalls;
  late int expiredCalls;
  late Future<AuthResponse> Function() refreshImpl;

  setUp(() {
    storage = FakeTokenStorage()
      ..access = 'access-old'
      ..refresh = 'refresh-old';
    adapter = _FakeAdapter();
    dio = Dio(BaseOptions(baseUrl: 'http://localhost'))..httpClientAdapter = adapter;
    refreshCalls = 0;
    expiredCalls = 0;
    refreshImpl = () async {
      refreshCalls++;
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final auth = makeAuthResponse(makeUser(), suffix: 'new');
      await storage.save(auth);
      return auth;
    };
    dio.interceptors.add(
      AuthInterceptor(
        dio: dio,
        renewal: SessionRenewal(
          storage: storage,
          refresh: () => refreshImpl(),
          onRenewed: (_) {},
          onEnded: () => expiredCalls++,
        ),
      ),
    );
  });

  test('adds the bearer to authenticated requests', () async {
    storage.access = 'access-new';
    await dio.get<dynamic>('/api/v1/auth/me');

    expect(adapter.requests.single.headers['Authorization'], 'Bearer access-new');
  });

  test('a 401 triggers a single shared refresh and retries every request', () async {
    final responses = await Future.wait([
      dio.get<dynamic>('/api/v1/auth/me'),
      dio.get<dynamic>('/api/v1/admin/users'),
      dio.get<dynamic>('/api/v1/app/info'),
    ]);

    expect(responses.map((r) => r.statusCode), everyElement(200));
    expect(refreshCalls, 1);
    expect(expiredCalls, 0);
    expect(adapter.requests, hasLength(6));
  });

  test('if the refresh is rejected it clears the session and reports it ended', () async {
    refreshImpl = () async {
      refreshCalls++;
      throw dioError(401);
    };

    await expectLater(
      dio.get<dynamic>('/api/v1/auth/me'),
      throwsA(isA<DioException>().having((e) => e.error, 'error', isA<SessionExpiredException>())),
    );
    expect(refreshCalls, 1);
    expect(expiredCalls, 1);
    expect(storage.refresh, isNull);
  });

  test('a network failure on refresh does not sign out', () async {
    refreshImpl = () async {
      refreshCalls++;
      throw dioError(null);
    };

    await expectLater(dio.get<dynamic>('/api/v1/auth/me'), throwsA(isA<DioException>()));
    expect(expiredCalls, 0);
    expect(storage.refresh, 'refresh-old');
  });

  test('the login 401 does not try to refresh', () async {
    await expectLater(
      dio.post<dynamic>('/api/v1/auth/login', data: {'email': 'a@example.com', 'password': 'x'}),
      throwsA(isA<DioException>()),
    );
    expect(refreshCalls, 0);
    expect(adapter.requests.single.headers.containsKey('Authorization'), isFalse);
  });

  test('does not retry more than once', () async {
    refreshImpl = () async {
      refreshCalls++;
      final auth = makeAuthResponse(makeUser(), suffix: 'bad');
      await storage.save(auth);
      return auth;
    };

    await expectLater(dio.get<dynamic>('/api/v1/auth/me'), throwsA(isA<DioException>()));
    expect(refreshCalls, 1);
    expect(adapter.requests, hasLength(2));
  });
}

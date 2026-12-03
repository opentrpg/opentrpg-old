import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';

import '../cache/cached_result.dart';
import '../cache/response_cache.dart';
import '../server/certificate_pinning.dart';
import '../server/server_url.dart';
import 'accept_language_interceptor.dart';
import 'api_error.dart';
import 'require_server_interceptor.dart';

export 'api_client_provider.dart';
export 'require_server_interceptor.dart' show ServerNotConfiguredException;

typedef FreshnessReporter = void Function(String key, DateTime? staleSince);

class ApiClient {
  ApiClient({
    required this.baseUrl,
    Dio? dio,
    String? pinnedFingerprint,
    ResponseCache? cache,
    this.onFreshness,
    HttpClientAdapter Function()? adapterFactory,
  }) : _adapterFactory =
           adapterFactory ??
           (dio == null ? () => _createAdapter(baseUrl, pinnedFingerprint) : null),
       dio = dio ?? _createDio(baseUrl),
       cache = cache ?? InMemoryResponseCache() {
    final factory = _adapterFactory;
    if (factory != null) this.dio.httpClientAdapter = factory();
  }

  final String baseUrl;
  final Dio dio;
  final ResponseCache cache;
  final FreshnessReporter? onFreshness;

  final HttpClientAdapter Function()? _adapterFactory;

  static Dio _createDio(String baseUrl) {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 30),
        headers: const {'Accept': 'application/json'},
      ),
    );
    dio.interceptors.addAll([RequireServerInterceptor(), AcceptLanguageInterceptor()]);
    return dio;
  }

  static HttpClientAdapter _createAdapter(String baseUrl, String? pinnedFingerprint) {
    final host = serverHost(baseUrl);
    if (pinnedFingerprint != null && host != null && baseUrl.startsWith('https://')) {
      return pinnedCertificateAdapter(host: host, fingerprint: pinnedFingerprint);
    }
    return IOHttpClientAdapter();
  }

  void resetConnections() {
    final factory = _adapterFactory;
    if (factory == null) return;
    final previous = dio.httpClientAdapter;
    dio.httpClientAdapter = factory();
    previous.close(force: true);
  }

  String absoluteUrl(String url) {
    if (url.contains('://')) return url;
    final base = baseUrl.replaceAll(RegExp(r'/+$'), '');
    return url.startsWith('/') ? '$base$url' : '$base/$url';
  }

  Future<CachedResult<T>> getCached<T>(
    String path, {
    Map<String, Object?>? query,
    required T Function(Object? json) parse,
  }) async {
    final params = <String, Object>{
      for (final entry in (query ?? const <String, Object?>{}).entries)
        if (entry.value != null) entry.key: entry.value!,
    };
    final key = responseCacheKey(path, params);

    final Response<Object?> response;
    try {
      response = await dio.get<Object?>(path, queryParameters: params.isEmpty ? null : params);
    } on DioException catch (error, stack) {
      if (!isNetworkFailure(error) && !isSessionEnded(error)) rethrow;
      final stale = await _readStale(key, parse);
      if (stale == null) Error.throwWithStackTrace(error, stack);
      onFreshness?.call(key, stale.fetchedAt);
      return stale;
    }

    final data = parse(response.data);
    final fetchedAt = DateTime.now().toUtc();
    try {
      await cache.write(key, jsonEncode(response.data), fetchedAt);
    } catch (_) {}
    onFreshness?.call(key, null);
    return CachedResult(data, isStale: false, fetchedAt: fetchedAt);
  }

  Future<CachedResult<T>?> _readStale<T>(String key, T Function(Object? json) parse) async {
    try {
      final entry = await cache.read(key);
      if (entry == null) return null;
      return CachedResult(parse(jsonDecode(entry.body)), isStale: true, fetchedAt: entry.fetchedAt);
    } catch (_) {
      return null;
    }
  }
}

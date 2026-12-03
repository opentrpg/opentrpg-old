import 'package:dio/dio.dart';

import '../network/api_error.dart';
import 'auth_repository.dart';
import 'session_renewal.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor({required this.dio, required this.renewal});

  final Dio dio;

  final SessionRenewal renewal;

  static const _retriedKey = 'auth_retried';
  static const _publicPaths = {
    '/api/v1/auth/login',
    '/api/v1/auth/refresh',
    '/api/v1/auth/password/forgot',
    '/api/v1/auth/password/set',
  };

  bool _isPublic(RequestOptions options) => _publicPaths.contains(options.path);

  static DioException sessionEnded(RequestOptions options) =>
      DioException(requestOptions: options, error: const SessionExpiredException());

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    if (_isPublic(options)) return handler.next(options);
    final token = await renewal.validToken();
    if (token == null && renewal.ended) {
      if (options.method.toUpperCase() != 'GET') renewal.onEnded();
      return handler.reject(sessionEnded(options));
    }
    if (token != null) options.headers['Authorization'] = 'Bearer $token';
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final request = err.requestOptions;
    if (err.response?.statusCode != 401 ||
        _isPublic(request) ||
        request.extra[_retriedKey] == true) {
      return handler.next(err);
    }

    final sent = request.headers['Authorization'];
    final String? token;
    try {
      token = await renewal.renew(sent is String ? sent.replaceFirst('Bearer ', '') : null);
    } on DioException catch (error) {
      return handler.next(_unreachable(request, error));
    }
    if (token == null) return handler.next(sessionEnded(request));

    try {
      final retry = request.copyWith(
        headers: {...request.headers, 'Authorization': 'Bearer $token'},
        extra: {...request.extra, _retriedKey: true},
      );
      handler.resolve(await dio.fetch<dynamic>(retry));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  DioException _unreachable(RequestOptions request, DioException cause) => DioException(
    requestOptions: request,
    type: isNetworkFailure(cause) ? cause.type : DioExceptionType.connectionError,
    error: cause.error ?? cause,
  );
}

import 'package:dio/dio.dart';

class ServerNotConfiguredException implements Exception {
  const ServerNotConfiguredException();

  @override
  String toString() => 'ServerNotConfiguredException';
}

class RequireServerInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (options.baseUrl.isEmpty && !options.path.contains('://')) {
      handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.unknown,
          error: const ServerNotConfiguredException(),
        ),
      );
      return;
    }
    handler.next(options);
  }
}

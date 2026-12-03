import 'package:dio/dio.dart';

import 'api_error.dart';

class ConnectivityInterceptor extends Interceptor {
  ConnectivityInterceptor(this._report);

  final void Function(bool reached) _report;

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    _report(true);
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (isNetworkFailure(err)) {
      _report(false);
    } else if (err.response != null) {
      _report(true);
    }
    handler.next(err);
  }
}

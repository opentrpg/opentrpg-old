import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LocalWrites {
  LocalWrites(this._clock);

  static const window = Duration(seconds: 5);
  static final _character = RegExp(r'/characters/([0-9a-fA-F-]{36})(?:/|$)');

  final DateTime Function() _clock;
  final Map<String, DateTime> _at = {};

  void mark(String characterId) => _at[characterId.toLowerCase()] = _clock();

  void markPath(String path) {
    final id = _character.firstMatch(path)?.group(1);
    if (id != null) mark(id);
  }

  bool recent(String characterId) {
    final at = _at[characterId.toLowerCase()];
    return at != null && _clock().difference(at) < window;
  }
}

final localWritesProvider = Provider<LocalWrites>((ref) => LocalWrites(DateTime.now));

class LocalWriteInterceptor extends Interceptor {
  LocalWriteInterceptor(this._writes);

  final LocalWrites _writes;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (options.method.toUpperCase() != 'GET') _writes.markPath(options.path);
    handler.next(options);
  }
}

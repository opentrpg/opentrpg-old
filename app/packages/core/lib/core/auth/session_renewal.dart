import 'dart:async';

import 'package:dio/dio.dart';

import 'auth_repository.dart';
import 'auth_response.dart';
import 'token_storage.dart';

bool isSessionRejection(DioException error) {
  final status = error.response?.statusCode;
  return status != null && status >= 400 && status < 500 && status != 408 && status != 429;
}

class SessionRenewal {
  SessionRenewal({
    required this.storage,
    required this.refresh,
    required this.onRenewed,
    required this.onEnded,
    this.margin = const Duration(seconds: 60),
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       _margin = margin;

  final TokenStorage storage;

  final Future<AuthResponse> Function() refresh;

  final void Function(AuthResponse auth) onRenewed;

  final void Function() onEnded;

  final Duration margin;

  final DateTime Function() _now;

  Future<String?>? _inFlight;
  bool _ended = false;
  Duration _margin;

  bool get ended => _ended;

  Future<String?> validToken() async {
    final token = await storage.readAccessToken();
    if (token == null) return null;
    _ended = false;
    final expiry = await storage.readAccessTokenExpiry();
    if (expiry == null || expiry.isAfter(_now().add(_margin))) return token;
    try {
      return await renew(token);
    } on DioException {
      return token;
    }
  }

  Future<String?> renew(String? staleToken) async {
    final current = await storage.readAccessToken();
    if (current != null && current != staleToken) return current;
    return _inFlight ??= _refresh().whenComplete(() => _inFlight = null);
  }

  Future<String?> _refresh() async {
    try {
      final auth = await refresh();
      final lifetime = auth.accessTokenExpiresAt.difference(_now());
      _margin = lifetime < margin * 4 ? lifetime ~/ 4 : margin;
      _ended = false;
      onRenewed(auth);
      return auth.accessToken;
    } on SessionExpiredException {
      await _end();
    } on DioException catch (error) {
      if (!isSessionRejection(error)) rethrow;
      await _end();
    }
    return null;
  }

  Future<void> _end() async {
    await storage.clear();
    if (_ended) return;
    _ended = true;
    onEnded();
  }
}

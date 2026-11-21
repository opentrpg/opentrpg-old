import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'auth_response.dart';

/// Where the session tokens live: the platform secure storage, or memory when
/// the platform has none (a Linux desktop without a Secret Service, where the
/// secure storage plugin aborts the process instead of failing).
abstract interface class SecretStore {
  Future<String?> read({required String key});
  Future<void> write({required String key, required String? value});
  Future<void> delete({required String key});
}

/// [SecretStore] backed by the platform keystore (Android Keystore, Secret
/// Service on Linux).
class PlatformSecretStore implements SecretStore {
  const PlatformSecretStore([this._storage = const FlutterSecureStorage()]);

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read({required String key}) => _storage.read(key: key);

  @override
  Future<void> write({required String key, required String? value}) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete({required String key}) => _storage.delete(key: key);
}

/// [SecretStore] that never touches disk: the session lasts until the app
/// closes. Used where no keystore exists; never falls back to plain files.
class MemorySecretStore implements SecretStore {
  final _values = <String, String>{};

  @override
  Future<String?> read({required String key}) async => _values[key];

  @override
  Future<void> write({required String key, required String? value}) async {
    if (value == null) {
      _values.remove(key);
    } else {
      _values[key] = value;
    }
  }

  @override
  Future<void> delete({required String key}) async => _values.remove(key);
}

/// Persists the session tokens in a [SecretStore] (the platform secure
/// storage by default).
///
/// The access token is also cached in memory so the HTTP interceptor does not
/// hit the keystore on every request.
class TokenStorage {
  TokenStorage([SecretStore? storage]) : _storage = storage ?? const PlatformSecretStore();

  static const _accessKey = 'auth.access_token';
  static const _refreshKey = 'auth.refresh_token';
  static const _expiryKey = 'auth.access_expires_at';

  final SecretStore _storage;

  bool _accessLoaded = false;
  String? _accessCache;

  Future<String?> readAccessToken() async {
    if (!_accessLoaded) {
      _accessCache = await _storage.read(key: _accessKey);
      _accessLoaded = true;
    }
    return _accessCache;
  }

  Future<String?> readRefreshToken() => _storage.read(key: _refreshKey);

  Future<DateTime?> readAccessTokenExpiry() async {
    final raw = await _storage.read(key: _expiryKey);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  Future<void> save(AuthResponse response) async {
    _accessCache = response.accessToken;
    _accessLoaded = true;
    await _storage.write(key: _accessKey, value: response.accessToken);
    await _storage.write(key: _refreshKey, value: response.refreshToken);
    await _storage.write(key: _expiryKey, value: response.accessTokenExpiresAt.toIso8601String());
  }

  Future<void> clear() async {
    _accessCache = null;
    _accessLoaded = true;
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
    await _storage.delete(key: _expiryKey);
  }
}

final tokenStorageProvider = Provider<TokenStorage>((ref) => TokenStorage());

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../cache/cache_maintenance.dart';
import '../network/api_error.dart';
import '../network/connectivity.dart';
import 'auth_repository.dart';
import 'auth_state.dart';
import 'cached_user_store.dart';
import 'device_language.dart';
import 'session_end.dart';
import 'token_storage.dart';
import 'user_dto.dart';

class AuthController extends Notifier<AuthState> {
  AuthRepository get _repository => ref.read(authRepositoryProvider);

  CachedUserStore get _cachedUser => ref.read(cachedUserStoreProvider);

  @override
  AuthState build() {
    ref.listen<bool>(connectivityProvider.select((status) => status.isOffline), (
      wasOffline,
      offline,
    ) {
      if (wasOffline == true && !offline) unawaited(_revalidate());
    });
    Future.microtask(_restore);
    return const AuthUnknown();
  }

  Future<void> _restore() async {
    AuthState next = const AuthSignedOut();
    try {
      if (await ref.read(tokenStorageProvider).readRefreshToken() != null) {
        try {
          final user = await _repository.me();
          await _cachedUser.save(user);
          next = AuthSignedIn(user);
          unawaited(_syncLanguage(user));
        } catch (error) {
          final cached = _cachedUser.read();
          if (!isNetworkFailure(error) || cached == null) rethrow;
          if (ref.mounted) ref.read(connectivityProvider.notifier).reportRequestFailed();
          next = AuthSignedIn(cached, isOffline: true);
        }
      }
    } catch (_) {}
    if (ref.mounted && state is AuthUnknown) state = next;
  }

  Future<void> _revalidate() async {
    final current = state;
    if (current is! AuthSignedIn || !current.isOffline) return;
    try {
      final user = await _repository.me();
      await _cachedUser.save(user);
      if (ref.mounted && state is AuthSignedIn) state = AuthSignedIn(user);
    } catch (_) {}
  }

  Future<void> login(String email, String password) async {
    final auth = await _repository.login(email, password);
    await _cachedUser.save(auth.user);
    ref.read(sessionEndProvider.notifier).clear();
    state = AuthSignedIn(auth.user);
    unawaited(_syncLanguage(auth.user));
  }

  Future<void> _syncLanguage(UserDto user) async {
    final language = ref.read(deviceLanguageProvider);
    if (language == null || language == user.language) return;
    try {
      updateUser(await _repository.updateLanguage(language));
    } catch (_) {}
  }

  Future<void> logout() async {
    await _repository.logout();
    ref.read(signInReturnProvider.notifier).clear();
    await _forgetSessionData();
    if (ref.mounted) state = const AuthSignedOut();
  }

  Future<void> signOutLocally() async {
    await ref.read(tokenStorageProvider).clear();
    await _forgetSessionData();
    if (ref.mounted) state = const AuthSignedOut();
  }

  void onSessionExpired() {
    if (!ref.mounted) return;
    final current = state;
    if (current is AuthSignedIn) return ref.read(sessionEndProvider.notifier).end(current.user);
    unawaited(_forgetSessionData());
    state = const AuthSignedOut();
  }

  Future<void> signInAgain({String? location}) async {
    final ended = ref.read(sessionEndProvider);
    if (ended != null) {
      ref.read(signInReturnProvider.notifier).remember((
        userId: ended.userId,
        email: ended.email,
        location: location,
      ));
    }
    ref.read(sessionEndProvider.notifier).clear();
    await signOutLocally();
  }

  Future<void> _forgetSessionData() async {
    if (!ref.mounted) return;
    final maintenance = ref.read(cacheMaintenanceProvider);
    await _cachedUser.clear();
    unawaited(maintenance.clearAll());
  }

  Future<void> updateProfile({String? displayName, bool? notificationsEnabled}) async {
    final user = await _repository.updateProfile(
      displayName: displayName,
      notificationsEnabled: notificationsEnabled,
    );
    updateUser(user);
  }

  void updateUser(UserDto user) {
    if (!ref.mounted || state is! AuthSignedIn) return;
    state = AuthSignedIn(user);
    unawaited(_cachedUser.save(user));
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(AuthController.new);

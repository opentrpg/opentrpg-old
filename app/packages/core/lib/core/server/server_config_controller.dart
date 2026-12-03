import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_controller.dart';
import 'app_session_epoch.dart';
import 'server_config.dart';
import 'server_config_repository.dart';
import 'server_url.dart';

class ServerConfigController extends Notifier<ServerConfig> {
  ServerConfigRepository get _repository => ref.read(serverConfigRepositoryProvider);

  @override
  ServerConfig build() => ref.watch(serverConfigRepositoryProvider).load();

  Future<void> setBaseUrl(String url) async {
    final normalized = normalizeServerUrl(url);
    final changed = normalized != state.baseUrl;
    if (changed) await _closeSession();
    await _update(state.copyWith(baseUrl: normalized).withRecent(normalized));
  }

  Future<void> clear() async {
    if (state.isConfigured) await _closeSession();
    await _update(state.copyWith(baseUrl: ''));
  }

  Future<void> removeRecent(String url) => _update(state.withoutRecent(url));

  Future<void> trustFingerprint(String host, String fingerprint) => _update(
    state.copyWith(
      trustedFingerprints: {...state.trustedFingerprints, host.toLowerCase(): fingerprint},
    ),
  );

  Future<void> untrust(String host) => _update(
    state.copyWith(trustedFingerprints: {...state.trustedFingerprints}..remove(host.toLowerCase())),
  );

  Future<void> _closeSession() async {
    await ref.read(authControllerProvider.notifier).signOutLocally();
    ref.read(appSessionEpochProvider.notifier).bump();
  }

  Future<void> _update(ServerConfig next) async {
    state = next;
    await _repository.save(next);
  }
}

final serverConfigProvider = NotifierProvider<ServerConfigController, ServerConfig>(
  ServerConfigController.new,
);

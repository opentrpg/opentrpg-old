import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/local_preferences.dart';

class AutoUpdateCheck extends Notifier<bool> {
  static const key = 'update.autoCheck';

  @override
  bool build() => ref.watch(localPreferencesProvider)?.getBool(key) ?? false;

  Future<void> set(bool enabled) async {
    state = enabled;
    await ref.read(localPreferencesProvider)?.setBool(key, enabled);
  }
}

final autoUpdateCheckProvider = NotifierProvider<AutoUpdateCheck, bool>(AutoUpdateCheck.new);

class AutoUpdateInstall extends Notifier<bool> {
  static const key = 'update.autoInstall';

  @override
  bool build() => ref.watch(localPreferencesProvider)?.getBool(key) ?? false;

  Future<void> set(bool enabled) async {
    state = enabled;
    await ref.read(localPreferencesProvider)?.setBool(key, enabled);
    if (enabled) await ref.read(autoUpdateCheckProvider.notifier).set(true);
  }
}

final autoUpdateInstallProvider = NotifierProvider<AutoUpdateInstall, bool>(AutoUpdateInstall.new);

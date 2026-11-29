import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/local_preferences.dart';

/// Whether the app asks GitHub for a new version when it opens (once a day).
/// Off until the user turns it on: the app does not reach GitHub on its own.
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

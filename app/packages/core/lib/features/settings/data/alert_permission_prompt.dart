import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/alerts/session_alerts.dart';
import '../../../core/storage/local_preferences.dart';

abstract final class AlertPromptPrefs {
  static const answered = 'alerts.prompt.answered';
  static const postponed = 'alerts.prompt.postponed';
}

final alertPromptPlatformProvider = Provider<bool>((ref) => !kIsWeb && Platform.isAndroid);

class AlertPermissionPrompt extends Notifier<bool> {
  static const offers = 2;

  @override
  bool build() => false;

  Future<bool> claim() async {
    if (state || !ref.read(alertPromptPlatformProvider)) return false;
    final prefs = ref.read(localPreferencesProvider);
    if (prefs == null || (prefs.getBool(AlertPromptPrefs.answered) ?? false)) return false;
    if ((prefs.getInt(AlertPromptPrefs.postponed) ?? 0) >= offers) return false;
    if (await ref.read(sessionAlertsProvider).notificationsPermitted) {
      prefs.setBool(AlertPromptPrefs.answered, true).ignore();
      return false;
    }
    if (state) return false;
    state = true;
    return true;
  }

  Future<bool> turnOn() async {
    ref.read(localPreferencesProvider)?.setBool(AlertPromptPrefs.answered, true).ignore();
    ref.read(alertSettingsProvider.notifier).setEnabled(true);
    return ref.read(sessionAlertsProvider).requestPermission();
  }

  void notNow() {
    final prefs = ref.read(localPreferencesProvider);
    if (prefs == null) return;
    prefs
        .setInt(AlertPromptPrefs.postponed, (prefs.getInt(AlertPromptPrefs.postponed) ?? 0) + 1)
        .ignore();
  }
}

final alertPermissionPromptProvider = NotifierProvider<AlertPermissionPrompt, bool>(
  AlertPermissionPrompt.new,
);

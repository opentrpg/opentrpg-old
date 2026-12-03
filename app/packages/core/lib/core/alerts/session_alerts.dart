import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/core_localizations.dart';
import '../../l10n/device_locale.dart';
import 'alert_settings.dart';
import 'notification_sink.dart';
import 'session_alert.dart';
import 'sound_player.dart';

export 'alert_cue.dart';
export 'alert_kind.dart';
export 'alert_settings.dart';
export 'notification_sink.dart';
export 'session_alert.dart';
export 'sound_player.dart';

final appInForegroundProvider = Provider<bool Function()>(
  (ref) =>
      () => switch (WidgetsBinding.instance.lifecycleState) {
        null || AppLifecycleState.resumed => true,
        _ => false,
      },
);

final alertClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

class SessionAlerts {
  SessionAlerts(this._ref);

  static const dedupeWindow = Duration(seconds: 10);

  final Ref _ref;
  final Map<String, DateTime> _recent = {};

  bool _seen(String key) {
    final now = _ref.read(alertClockProvider)();
    _recent.removeWhere((_, at) => now.difference(at) > dedupeWindow);
    if (_recent.containsKey(key)) return true;
    _recent[key] = now;
    return false;
  }

  Future<bool> deliver(SessionAlert alert, {VoidCallback? inApp}) async {
    inApp?.call();
    if (_seen(alert.key)) return false;
    final settings = _ref.read(alertSettingsProvider);
    if (!settings.enabled || !settings.isOn(alert.kind)) return false;
    if (_ref.read(appInForegroundProvider)()) return false;
    if (settings.sound && alert.cue != null) {
      await _guard(() => _ref.read(soundPlayerProvider).play(alert.cue!, volume: settings.volume));
    }
    final body = alert.secret
        ? lookupCoreLocalizations(deviceLocale()).alertsSecretBody
        : alert.body;
    await _guard(
      () => _ref
          .read(notificationSinkProvider)
          .show(
            alert.notificationId,
            alert.title,
            body,
            secret: alert.secret,
            quiet: alert.quiet,
            vibrate: settings.vibration,
          ),
    );
    return true;
  }

  Future<bool> requestPermission() async {
    try {
      return await _ref.read(notificationSinkProvider).requestPermission();
    } catch (_) {
      return false;
    }
  }

  Future<bool> get notificationsPermitted async {
    try {
      return await _ref.read(notificationSinkProvider).isPermitted;
    } catch (_) {
      return false;
    }
  }

  Future<void> _guard(Future<Object?> Function() action) async {
    try {
      await action();
    } catch (_) {
      return;
    }
  }
}

final sessionAlertsProvider = Provider<SessionAlerts>(SessionAlerts.new);

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/core_localizations.dart';
import '../../l10n/device_locale.dart';
import 'alert_cue.dart';
import 'alert_settings.dart';
import 'notification_sink.dart';
import 'session_alert.dart';
import 'sound_player.dart';
import 'sound_resolver.dart';

export 'alert_cue.dart';
export 'alert_kind.dart';
export 'alert_settings.dart';
export 'notification_sink.dart';
export 'session_alert.dart';
export 'sound_player.dart';
export 'sound_resolver.dart';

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
      await _guard(() => _sound(alert.campaignId, alert.cue, settings.volume));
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

  Future<void> playElementSound(String campaignId, String index, {AlertCue? cue}) async {
    final settings = _ref.read(alertSettingsProvider);
    if (!settings.enabled || !settings.sound) return;
    await _guard(() => _sound(campaignId, cue, settings.volume, element: index));
  }

  Future<void> _sound(String? campaignId, AlertCue? cue, double volume, {String? element}) async {
    final player = _ref.read(soundPlayerProvider);
    final path = campaignId == null ? null : await _resolve(campaignId, cue, element);
    if (path != null && await player.playFile(path, volume: volume)) return;
    if (cue != null) await player.play(cue, volume: volume);
  }

  Future<String?> _resolve(String campaignId, AlertCue? cue, String? element) async {
    try {
      return await _ref.read(soundResolverProvider)(campaignId, cue: cue, elementSound: element);
    } catch (_) {
      return null;
    }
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

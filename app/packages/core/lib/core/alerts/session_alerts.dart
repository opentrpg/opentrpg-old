import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/core_localizations.dart';
import '../../l10n/device_locale.dart';
import 'alert_burst.dart';
import 'alert_cue.dart';
import 'alert_kind.dart';
import 'alert_screens.dart';
import 'alert_settings.dart';
import 'alert_title.dart';
import 'notification_sink.dart';
import 'session_alert.dart';
import 'sound_player.dart';
import 'sound_resolver.dart';

export 'alert_cue.dart';
export 'alert_kind.dart';
export 'alert_screens.dart';
export 'alert_settings.dart';
export 'alert_title.dart';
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

final alertHapticsProvider = Provider<Future<void> Function()>((ref) => HapticFeedback.vibrate);

class SessionAlerts {
  SessionAlerts(this._ref);

  static const dedupeWindow = Duration(seconds: 10);

  final Ref _ref;
  final Map<String, DateTime> _recent = {};
  final Set<String> _once = {};
  final AlertBurst _burst = AlertBurst();

  DateTime get _now => _ref.read(alertClockProvider)();

  bool _seen(SessionAlert alert) {
    if (alert.once && !_once.add(alert.key)) return true;
    final now = _now;
    _recent.removeWhere((_, at) => now.difference(at) > dedupeWindow);
    if (_recent.containsKey(alert.key)) return true;
    _recent[alert.key] = now;
    return false;
  }

  void catchUp() => _burst.catchUp(_now);

  Future<bool> deliver(SessionAlert alert, {VoidCallback? inApp}) async {
    inApp?.call();
    if (_seen(alert)) return false;
    final settings = _ref.read(alertSettingsProvider);
    if (!settings.enabled || !settings.isOn(alert.kind)) return false;
    final background = !_ref.read(appInForegroundProvider)();
    final screen = alert.screen;
    if (!background &&
        screen != null &&
        _ref.read(openAlertScreensProvider.notifier).isOpen(screen)) {
      return false;
    }
    final cue = alert.cue;
    if (cue != null && settings.sounds(cue) && _burst.admit(cue, _now)) {
      final volume = settings.volumeOf(cue) * (alert.quiet ? 0.5 : 1);
      await _guard(() => _sound(settings, alert.campaignId, cue, volume));
    }
    final notify = switch (alert.kind.notify) {
      AlertNotify.always => true,
      AlertNotify.background => background,
      AlertNotify.never => false,
    };
    if (notify) {
      await _show(alert, settings);
    } else if (cue != null && settings.vibration) {
      await _guard(_ref.read(alertHapticsProvider));
    }
    return true;
  }

  Future<void> _show(SessionAlert alert, AlertSettings settings) {
    final l = lookupCoreLocalizations(deviceLocale());
    final title = alert.title ?? _ref.read(alertTitleProvider)(alert.campaignId);
    return _guard(
      () => _ref
          .read(notificationSinkProvider)
          .show(
            alert.notificationId,
            title,
            alert.secret ? l.alertsSecretBody : alert.body,
            secret: alert.secret,
            quiet: alert.quiet,
            vibrate: settings.vibration,
          ),
    );
  }

  Future<bool> playCue(AlertCue cue, {String? campaignId, bool burst = false}) async {
    final settings = _ref.read(alertSettingsProvider);
    if (!settings.sounds(cue)) return false;
    if (burst && !_burst.admit(cue, _now)) return false;
    await _guard(() => _sound(settings, campaignId, cue, settings.volumeOf(cue)));
    return true;
  }

  Future<void> playElementSound(String campaignId, String index, {AlertCue? cue}) async {
    final settings = _ref.read(alertSettingsProvider);
    if (!settings.enabled || !settings.sound || !settings.packSounds) return;
    await _guard(() => _sound(settings, campaignId, cue, settings.volume, element: index));
  }

  Future<void> _sound(
    AlertSettings settings,
    String? campaignId,
    AlertCue? cue,
    double volume, {
    String? element,
  }) async {
    final player = _ref.read(soundPlayerProvider);
    final path = campaignId == null || !settings.packSounds
        ? null
        : await _resolve(campaignId, cue, element);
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

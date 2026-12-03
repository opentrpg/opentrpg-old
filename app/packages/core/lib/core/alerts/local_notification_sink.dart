import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../l10n/core_localizations.dart';
import '../../l10n/device_locale.dart';
import 'notification_sink.dart';

class LocalNotificationSink implements NotificationSink {
  LocalNotificationSink(this._plugin);

  static const _alerts = 'session_alerts';
  static const _still = 'session_alerts_still';
  static const _quiet = 'session_alerts_quiet';

  final FlutterLocalNotificationsPlugin _plugin;

  static Future<NotificationSink> create({FlutterLocalNotificationsPlugin? plugin}) async {
    final notifications = plugin ?? FlutterLocalNotificationsPlugin();
    final l = lookupCoreLocalizations(deviceLocale());
    try {
      final ready = await notifications.initialize(
        settings: InitializationSettings(
          android: const AndroidInitializationSettings('@mipmap/ic_launcher'),
          linux: LinuxInitializationSettings(defaultActionName: l.alertsOpenAction),
        ),
      );
      return ready == false ? const NoopNotificationSink() : LocalNotificationSink(notifications);
    } catch (_) {
      return const NoopNotificationSink();
    }
  }

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  static AndroidNotificationDetails androidDetails(
    CoreLocalizations l, {
    required bool secret,
    required bool quiet,
    required bool vibrate,
  }) {
    final (id, name) = quiet
        ? (_quiet, l.alertsChannelQuiet)
        : vibrate
        ? (_alerts, l.alertsChannelAlerts)
        : (_still, l.alertsChannelStill);
    return AndroidNotificationDetails(
      id,
      name,
      importance: quiet ? Importance.low : Importance.high,
      priority: quiet ? Priority.low : Priority.high,
      playSound: false,
      enableVibration: vibrate && !quiet,
      visibility: secret ? NotificationVisibility.secret : NotificationVisibility.private,
      category: AndroidNotificationCategory.event,
    );
  }

  @override
  Future<void> show(
    int id,
    String title,
    String body, {
    bool secret = false,
    bool quiet = false,
    bool vibrate = true,
  }) {
    final l = lookupCoreLocalizations(deviceLocale());
    return _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: androidDetails(l, secret: secret, quiet: quiet, vibrate: vibrate),
        linux: LinuxNotificationDetails(
          urgency: quiet ? LinuxNotificationUrgency.low : LinuxNotificationUrgency.normal,
          suppressSound: true,
          category: LinuxNotificationCategory.imReceived,
        ),
      ),
    );
  }

  @override
  Future<bool> requestPermission() async =>
      await _android?.requestNotificationsPermission() ?? true;

  @override
  Future<bool> get isPermitted async => await _android?.areNotificationsEnabled() ?? true;

  @override
  Future<void> openSettings() async {
    try {
      await _plugin.openAppNotificationSettings();
    } catch (_) {
      return;
    }
  }
}

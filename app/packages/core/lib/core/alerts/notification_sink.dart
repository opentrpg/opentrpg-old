import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract interface class NotificationSink {
  Future<void> show(
    int id,
    String title,
    String body, {
    bool secret = false,
    bool quiet = false,
    bool vibrate = true,
  });

  Future<bool> requestPermission();

  Future<bool> get isPermitted;

  Future<void> openSettings();
}

class NoopNotificationSink implements NotificationSink {
  const NoopNotificationSink();

  @override
  Future<void> show(
    int id,
    String title,
    String body, {
    bool secret = false,
    bool quiet = false,
    bool vibrate = true,
  }) async {}

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<bool> get isPermitted async => true;

  @override
  Future<void> openSettings() async {}
}

final notificationSinkProvider = Provider<NotificationSink>((ref) => const NoopNotificationSink());

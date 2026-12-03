import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';

import '../../l10n/core_localizations.dart';
import '../../l10n/device_locale.dart';
import 'background_connection.dart';

const _disconnect = 'disconnect';

@pragma('vm:entry-point')
void backgroundConnectionTask() => FlutterForegroundTask.setTaskHandler(BackgroundConnectionTask());

class BackgroundConnectionTask extends TaskHandler {
  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {}

  @override
  void onRepeatEvent(DateTime timestamp) {}

  @override
  Future<void> onDestroy(DateTime timestamp, bool isTimeout) async {}

  @override
  void onNotificationButtonPressed(String id) {
    if (id != _disconnect) return;
    FlutterForegroundTask.sendDataToMain(_disconnect);
    unawaited(FlutterForegroundTask.stopService());
  }
}

class ForegroundServiceConnection implements BackgroundConnection {
  ForegroundServiceConnection._();

  static const serviceId = 4810;
  static const channelId = 'session_connection';

  final _requests = StreamController<void>.broadcast();
  Future<void> _queue = Future.value();
  bool _running = false;

  static BackgroundConnection create() {
    if (kIsWeb || !Platform.isAndroid) {
      return const NoopBackgroundConnection();
    }
    try {
      FlutterForegroundTask.initCommunicationPort();
      FlutterForegroundTask.init(
        androidNotificationOptions: AndroidNotificationOptions(
          channelId: channelId,
          channelName: lookupCoreLocalizations(deviceLocale()).backgroundConnectionChannel,
          channelImportance: NotificationChannelImportance.LOW,
          priority: NotificationPriority.LOW,
          onlyAlertOnce: true,
          visibility: NotificationVisibility.VISIBILITY_PRIVATE,
        ),
        iosNotificationOptions: const IOSNotificationOptions(showNotification: false),
        foregroundTaskOptions: ForegroundTaskOptions(
          eventAction: ForegroundTaskEventAction.nothing(),
          allowWakeLock: true,
          allowAutoRestart: false,
          stopWithTask: true,
        ),
      );
      final connection = ForegroundServiceConnection._();
      FlutterForegroundTask.addTaskDataCallback(connection._onTaskData);
      return connection;
    } catch (_) {
      return const NoopBackgroundConnection();
    }
  }

  @override
  bool get isRunning => _running;

  @override
  Stream<void> get disconnectRequests => _requests.stream;

  @override
  Future<void> start(String campaignName) => _enqueue(() async {
    final l = lookupCoreLocalizations(deviceLocale());
    final text = l.backgroundConnectionText(campaignName);
    final buttons = [NotificationButton(id: _disconnect, text: l.backgroundConnectionDisconnect)];
    final result = await FlutterForegroundTask.isRunningService
        ? await FlutterForegroundTask.updateService(
            notificationTitle: campaignName,
            notificationText: text,
            notificationButtons: buttons,
          )
        : await FlutterForegroundTask.startService(
            serviceId: serviceId,
            notificationTitle: campaignName,
            notificationText: text,
            notificationButtons: buttons,
            callback: backgroundConnectionTask,
          );
    _running = result is ServiceRequestSuccess;
  });

  @override
  Future<void> stop() => _enqueue(() async {
    _running = false;
    if (await FlutterForegroundTask.isRunningService) await FlutterForegroundTask.stopService();
  });

  void _onTaskData(Object data) {
    if (data != _disconnect) return;
    _requests.add(null);
    unawaited(stop());
  }

  Future<void> _enqueue(Future<void> Function() action) =>
      _queue = _queue.then((_) => action()).catchError((Object _) {});
}

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/alerts/local_notification_sink.dart';
import 'package:opentrpg_core/core/alerts/notification_sink.dart';

const _channel = MethodChannel('dexterous.com/flutter/local_notifications');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<MethodCall> calls;
  var enabled = false;

  setUp(() {
    calls = [];
    enabled = false;
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      _channel,
      (call) async {
        calls.add(call);
        return switch (call.method) {
          'initialize' => true,
          'areNotificationsEnabled' => enabled,
          'requestNotificationsPermission' => enabled,
          'openAppNotificationSettings' => true,
          _ => null,
        };
      },
    );
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      _channel,
      null,
    );
  });

  Map<Object?, Object?> specifics(MethodCall call) =>
      (call.arguments as Map)['platformSpecifics'] as Map<Object?, Object?>;

  test('a secret notification is hidden on the lock screen and plays no own sound', () async {
    final sink = await LocalNotificationSink.create();
    expect(sink, isA<LocalNotificationSink>());

    await sink.show(7, 'Lost Mine', 'Secret message', secret: true);

    final show = calls.singleWhere((c) => c.method == 'show');
    expect((show.arguments as Map)['id'], 7);
    expect((show.arguments as Map)['body'], 'Secret message');
    final android = specifics(show);
    expect(android['visibility'], NotificationVisibility.secret.index);
    expect(android['playSound'], isFalse);
    expect(android['enableVibration'], isTrue);
    expect(android['channelId'], 'session_alerts');
  });

  test('a quiet notification uses the quiet channel without vibration', () async {
    final sink = await LocalNotificationSink.create();

    await sink.show(8, 'Lost Mine', 'A new day begins', quiet: true);

    final android = specifics(calls.singleWhere((c) => c.method == 'show'));
    expect(android['channelId'], 'session_alerts_quiet');
    expect(android['enableVibration'], isFalse);
    expect(android['visibility'], NotificationVisibility.private.index);
  });

  test('a denied permission is reported and the settings can be opened', () async {
    final sink = await LocalNotificationSink.create();

    expect(await sink.requestPermission(), isFalse);
    expect(await sink.isPermitted, isFalse);
    await sink.openSettings();

    expect(calls.map((c) => c.method), contains('openAppNotificationSettings'));
  });

  test('a plugin that cannot start falls back to no notifications', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      _channel,
      (call) async => throw PlatformException(code: 'unavailable'),
    );

    expect(await LocalNotificationSink.create(), isA<NoopNotificationSink>());
  });
}

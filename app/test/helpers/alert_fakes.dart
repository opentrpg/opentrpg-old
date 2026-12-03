import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:opentrpg_core/core/alerts/session_alerts.dart';
import 'package:opentrpg_core/core/realtime/background_connection.dart';
import 'package:opentrpg_core/core/storage/local_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef ShownNotification = ({
  int id,
  String title,
  String body,
  bool secret,
  bool quiet,
  bool vibrate,
});

class RecordingNotificationSink implements NotificationSink {
  RecordingNotificationSink({this.permitted = true});

  bool permitted;
  final List<ShownNotification> shown = [];
  int permissionRequests = 0;
  int settingsOpened = 0;

  @override
  Future<void> show(
    int id,
    String title,
    String body, {
    bool secret = false,
    bool quiet = false,
    bool vibrate = true,
  }) async =>
      shown.add((id: id, title: title, body: body, secret: secret, quiet: quiet, vibrate: vibrate));

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return permitted;
  }

  @override
  Future<bool> get isPermitted async => permitted;

  @override
  Future<void> openSettings() async => settingsOpened++;
}

class RecordingSoundPlayer implements SoundPlayer {
  final List<({AlertCue cue, double volume})> played = [];
  final List<String> files = [];
  bool filesPlay = true;

  List<AlertCue> get cues => [for (final p in played) p.cue];

  @override
  Future<void> play(AlertCue cue, {double volume = 1}) async =>
      played.add((cue: cue, volume: volume));

  @override
  Future<bool> playFile(String path, {double volume = 1}) async {
    files.add(path);
    return filesPlay;
  }
}

typedef ResolvedSound = ({String campaignId, AlertCue? cue, String? elementSound});

class AlertProbe {
  AlertProbe({this.foreground = true, bool permitted = true})
    : sink = RecordingNotificationSink(permitted: permitted);

  bool foreground;
  DateTime now = DateTime(2026, 12, 4, 20);
  final RecordingNotificationSink sink;
  final RecordingSoundPlayer sounds = RecordingSoundPlayer();
  final List<ResolvedSound> resolved = [];
  String? packSound;
  int vibrations = 0;

  List<Override> get overrides => [
    notificationSinkProvider.overrideWithValue(sink),
    soundPlayerProvider.overrideWithValue(sounds),
    appInForegroundProvider.overrideWithValue(() => foreground),
    alertClockProvider.overrideWithValue(() => now),
    alertHapticsProvider.overrideWithValue(() async => vibrations++),
    soundResolverProvider.overrideWithValue((campaignId, {cue, elementSound}) async {
      resolved.add((campaignId: campaignId, cue: cue, elementSound: elementSound));
      return packSound;
    }),
  ];
}

class RecordingBackgroundConnection implements BackgroundConnection {
  final List<String> started = [];
  final _requests = StreamController<void>.broadcast();
  bool _running = false;

  @override
  Future<void> start(String campaignName) async {
    started.add(campaignName);
    _running = true;
  }

  @override
  Future<void> stop() async => _running = false;

  @override
  bool get isRunning => _running;

  @override
  Stream<void> get disconnectRequests => _requests.stream;

  void pressDisconnect() => _requests.add(null);
}

Future<(ProviderContainer, AlertProbe)> alertsContainer({
  bool foreground = true,
  Map<String, Object> prefs = const {},
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final stored = await SharedPreferences.getInstance();
  final probe = AlertProbe(foreground: foreground);
  final container = ProviderContainer(
    overrides: [...probe.overrides, localPreferencesProvider.overrideWithValue(stored)],
  );
  addTearDown(container.dispose);
  return (container, probe);
}

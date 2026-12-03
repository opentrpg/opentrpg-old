import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:opentrpg_core/core/alerts/session_alerts.dart';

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

  List<AlertCue> get cues => [for (final p in played) p.cue];

  @override
  Future<void> play(AlertCue cue, {double volume = 1}) async =>
      played.add((cue: cue, volume: volume));
}

class AlertProbe {
  AlertProbe({this.foreground = true, bool permitted = true})
    : sink = RecordingNotificationSink(permitted: permitted);

  bool foreground;
  DateTime now = DateTime(2026, 12, 4, 20);
  final RecordingNotificationSink sink;
  final RecordingSoundPlayer sounds = RecordingSoundPlayer();

  List<Override> get overrides => [
    notificationSinkProvider.overrideWithValue(sink),
    soundPlayerProvider.overrideWithValue(sounds),
    appInForegroundProvider.overrideWithValue(() => foreground),
    alertClockProvider.overrideWithValue(() => now),
  ];
}

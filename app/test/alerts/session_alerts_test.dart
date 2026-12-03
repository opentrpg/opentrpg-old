import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/alerts/session_alerts.dart';
import 'package:opentrpg_core/core/storage/local_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/alert_fakes.dart';

const _level = SessionAlert(
  kind: AlertKind.levelGranted,
  key: 'level-up:ch1',
  title: 'Lost Mine',
  body: 'You can go up to level 4!',
  cue: AlertCue.levelUp,
);

Future<(ProviderContainer, AlertProbe)> _container({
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

void main() {
  test('in the foreground only the in-app notice is shown, as today', () async {
    final (container, probe) = await _container();
    var inApp = 0;

    final raised = await container
        .read(sessionAlertsProvider)
        .deliver(_level, inApp: () => inApp++);

    expect(raised, isFalse);
    expect(inApp, 1);
    expect(probe.sounds.played, isEmpty);
    expect(probe.sink.shown, isEmpty);
  });

  test('in the background an alert becomes a system notification', () async {
    final (container, probe) = await _container(foreground: false);

    await container.read(sessionAlertsProvider).deliver(_level);

    final shown = probe.sink.shown.single;
    expect(shown.title, 'Lost Mine');
    expect(shown.body, 'You can go up to level 4!');
    expect(shown.secret, isFalse);
    expect(shown.vibrate, isTrue);
    expect(probe.sounds.cues, [AlertCue.levelUp]);
    expect(probe.sounds.played.single.volume, 0.7);
  });

  test('a secret message never puts its text in the notification', () async {
    final (container, probe) = await _container(foreground: false);

    await container
        .read(sessionAlertsProvider)
        .deliver(
          const SessionAlert(
            kind: AlertKind.secretMessage,
            key: 'message:m1',
            title: 'Lost Mine',
            body: 'The innkeeper is a spy',
            cue: AlertCue.message,
            secret: true,
          ),
        );

    final shown = probe.sink.shown.single;
    expect(shown.secret, isTrue);
    expect(shown.body, 'Secret message');
    expect(shown.body, isNot(contains('innkeeper')));
  });

  test('the same event twice within the window alerts once in the background', () async {
    final (container, probe) = await _container(foreground: false);
    final alerts = container.read(sessionAlertsProvider);
    var inApp = 0;

    expect(await alerts.deliver(_level, inApp: () => inApp++), isTrue);
    expect(await alerts.deliver(_level, inApp: () => inApp++), isFalse);
    probe.now = probe.now.add(SessionAlerts.dedupeWindow + const Duration(seconds: 1));
    expect(await alerts.deliver(_level, inApp: () => inApp++), isTrue);

    expect(inApp, 3);
    expect(probe.sink.shown, hasLength(2));
    expect(probe.sounds.played, hasLength(2));
  });

  test('alerts off keep the in-app notice but stay silent', () async {
    final (container, probe) = await _container(
      foreground: false,
      prefs: {AlertPrefs.enabled: false},
    );
    var inApp = 0;

    await container.read(sessionAlertsProvider).deliver(_level, inApp: () => inApp++);

    expect(inApp, 1);
    expect(probe.sounds.played, isEmpty);
    expect(probe.sink.shown, isEmpty);
  });

  test('an event switched off and the sound switched off are respected', () async {
    final (container, probe) = await _container(
      foreground: false,
      prefs: {AlertPrefs.event(AlertKind.levelGranted): false, AlertPrefs.sound: false},
    );
    final alerts = container.read(sessionAlertsProvider);

    await alerts.deliver(_level);
    await alerts.deliver(
      const SessionAlert(
        kind: AlertKind.rest,
        key: 'rest:',
        title: 'Lost Mine',
        body: 'Rest',
        cue: AlertCue.rest,
      ),
    );

    expect(probe.sounds.played, isEmpty);
    expect(probe.sink.shown.single.body, 'Rest');
  });

  test('a quiet alert goes to the quiet channel without vibration request', () async {
    final (container, probe) = await _container(
      foreground: false,
      prefs: {AlertPrefs.event(AlertKind.newDay): true, AlertPrefs.vibration: false},
    );

    await container
        .read(sessionAlertsProvider)
        .deliver(
          const SessionAlert(
            kind: AlertKind.newDay,
            key: 'new-day:',
            title: 'Lost Mine',
            body: 'A new day begins',
            quiet: true,
          ),
        );

    final shown = probe.sink.shown.single;
    expect(shown.quiet, isTrue);
    expect(shown.vibrate, isFalse);
    expect(probe.sounds.played, isEmpty);
  });

  test('the permission is only asked when a caller requests it', () async {
    final (container, probe) = await _container(foreground: false);
    final alerts = container.read(sessionAlertsProvider);

    await alerts.deliver(_level);
    expect(probe.sink.permissionRequests, 0);

    probe.sink.permitted = false;
    expect(await alerts.requestPermission(), isFalse);
    expect(await alerts.notificationsPermitted, isFalse);
    expect(probe.sink.permissionRequests, 1);
  });

  test('without host adapters the defaults are silent and send nothing', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(soundPlayerProvider), isA<SilentSoundPlayer>());
    expect(container.read(notificationSinkProvider), isA<NoopNotificationSink>());
    expect(await container.read(notificationSinkProvider).isPermitted, isTrue);
  });
}

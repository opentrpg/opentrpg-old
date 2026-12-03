import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/alerts/session_alerts.dart';

import '../helpers/alert_fakes.dart';

const _level = SessionAlert(
  kind: AlertKind.levelGranted,
  key: 'level-up:ch1',
  title: 'Lost Mine',
  body: 'You can go up to level 4!',
);

const _approved = SessionAlert(
  kind: AlertKind.requestApproved,
  key: 'request:cr1',
  title: 'Lost Mine',
  body: 'Approved',
);

void main() {
  test('in the foreground a row that always notifies sounds and notifies', () async {
    final (container, probe) = await alertsContainer();
    var inApp = 0;

    final raised = await container
        .read(sessionAlertsProvider)
        .deliver(_level, inApp: () => inApp++);

    expect(raised, isTrue);
    expect(inApp, 1);
    expect(probe.sounds.cues, [AlertCue.levelUp]);
    expect(probe.sounds.played.single.volume, 0.7);
    expect(probe.sink.shown.single.body, 'You can go up to level 4!');
  });

  test(
    'a background-only row sounds and vibrates in the foreground without a notification',
    () async {
      final (container, probe) = await alertsContainer();

      await container.read(sessionAlertsProvider).deliver(_approved);

      expect(probe.sounds.cues, [AlertCue.approved]);
      expect(probe.sink.shown, isEmpty);
      expect(probe.vibrations, 1);
    },
  );

  test('a background-only row notifies in the background', () async {
    final (container, probe) = await alertsContainer(foreground: false);

    await container.read(sessionAlertsProvider).deliver(_approved);

    expect(probe.sink.shown.single.body, 'Approved');
    expect(probe.vibrations, 0);
  });

  test('with the related screen open nothing sounds, unless the app is hidden', () async {
    final (container, probe) = await alertsContainer();
    final screens = container.read(openAlertScreensProvider.notifier)
      ..open(AlertScreens.approvals('C1'));
    const request = SessionAlert(
      kind: AlertKind.dmRequest,
      key: 'change:cr1',
      title: 'Lost Mine',
      body: 'Thorin is waiting for your approval',
      screen: 'approvals:c1',
    );
    final alerts = container.read(sessionAlertsProvider);

    expect(await alerts.deliver(request), isFalse);
    expect(probe.sounds.played, isEmpty);

    probe.foreground = false;
    expect(
      await alerts.deliver(
        const SessionAlert(
          kind: AlertKind.dmRequest,
          key: 'change:cr2',
          title: 'Lost Mine',
          screen: 'approvals:c1',
        ),
      ),
      isTrue,
    );
    expect(probe.sounds.cues, [AlertCue.request]);
    expect(probe.sink.shown, hasLength(1));

    screens.close(AlertScreens.approvals('c1'));
    expect(container.read(openAlertScreensProvider), isEmpty);
  });

  test('a secret message never puts its text in the notification', () async {
    final (container, probe) = await alertsContainer(foreground: false);

    await container
        .read(sessionAlertsProvider)
        .deliver(
          const SessionAlert(
            kind: AlertKind.secretMessage,
            key: 'message:m1',
            title: 'Lost Mine',
            body: 'The innkeeper is a spy',
            secret: true,
          ),
        );

    final shown = probe.sink.shown.single;
    expect(shown.secret, isTrue);
    expect(shown.body, 'Secret message from the DM');
  });

  test('the same event alerts once within the window, and a once key never again', () async {
    final (container, probe) = await alertsContainer(foreground: false);
    final alerts = container.read(sessionAlertsProvider);
    const once = SessionAlert(kind: AlertKind.yourTurn, key: 'turn:c1:2:x', once: true);

    expect(await alerts.deliver(_level), isTrue);
    expect(await alerts.deliver(_level), isFalse);
    expect(await alerts.deliver(once), isTrue);
    probe.now = probe.now.add(SessionAlerts.dedupeWindow + const Duration(seconds: 1));
    expect(await alerts.deliver(_level), isTrue);
    expect(await alerts.deliver(once), isFalse);
  });

  test('alerts off, a row off and the sound off are respected', () async {
    final (container, probe) = await alertsContainer(
      foreground: false,
      prefs: {AlertPrefs.event(AlertKind.levelGranted): false, AlertPrefs.sound: false},
    );
    final alerts = container.read(sessionAlertsProvider);

    await alerts.deliver(_level);
    await alerts.deliver(const SessionAlert(kind: AlertKind.rest, key: 'rest:', body: 'Rest'));
    container.read(alertSettingsProvider.notifier).setEnabled(false);
    await alerts.deliver(const SessionAlert(kind: AlertKind.rest, key: 'rest:2', body: 'Rest'));

    expect(probe.sounds.played, isEmpty);
    expect(probe.sink.shown.single.body, 'Rest');
  });

  test('a quiet new day plays the soft rest at half volume on the quiet channel', () async {
    final (container, probe) = await alertsContainer(
      foreground: false,
      prefs: {AlertPrefs.vibration: false},
    );

    await container
        .read(sessionAlertsProvider)
        .deliver(const SessionAlert(kind: AlertKind.newDay, key: 'new-day:'));

    expect(probe.sink.shown.single.quiet, isTrue);
    expect(probe.sink.shown.single.vibrate, isFalse);
    expect(probe.sounds.played.single, (cue: AlertCue.rest, volume: 0.35));
  });

  test('the removal notifies without a sound', () async {
    final (container, probe) = await alertsContainer();

    await container
        .read(sessionAlertsProvider)
        .deliver(const SessionAlert(kind: AlertKind.removed, key: 'removed:c1', body: 'Bye'));

    expect(probe.sounds.played, isEmpty);
    expect(probe.sink.shown.single.body, 'Bye');
  });

  test('the permission is only asked when a caller requests it', () async {
    final (container, probe) = await alertsContainer(foreground: false);
    final alerts = container.read(sessionAlertsProvider);

    await alerts.deliver(_level);
    expect(probe.sink.permissionRequests, 0);

    probe.sink.permitted = false;
    expect(await alerts.requestPermission(), isFalse);
    expect(await alerts.notificationsPermitted, isFalse);
    expect(probe.sink.permissionRequests, 1);
  });
}

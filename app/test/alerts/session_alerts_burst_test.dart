import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/alerts/session_alerts.dart';

import '../helpers/alert_fakes.dart';

SessionAlert _alert(AlertKind kind, String key) => SessionAlert(kind: kind, key: key, title: 'T');

void main() {
  test('events within 3 s give one sound unless a higher one arrives', () async {
    final (container, probe) = await alertsContainer(foreground: false);
    final alerts = container.read(sessionAlertsProvider);

    await alerts.deliver(_alert(AlertKind.rest, 'rest:1'));
    probe.now = probe.now.add(const Duration(seconds: 1));
    await alerts.deliver(_alert(AlertKind.shopOpened, 'shop:1'));
    await alerts.deliver(_alert(AlertKind.requestApproved, 'request:1'));
    await alerts.deliver(_alert(AlertKind.secretMessage, 'message:1'));
    await alerts.deliver(_alert(AlertKind.levelGranted, 'level:1'));
    probe.now = probe.now.add(const Duration(seconds: 4));
    await alerts.deliver(_alert(AlertKind.shopOpened, 'shop:2'));

    expect(probe.sounds.cues, [
      AlertCue.rest,
      AlertCue.approved,
      AlertCue.message,
      AlertCue.levelUp,
      AlertCue.shop,
    ]);
    expect(probe.sink.shown, hasLength(6));
  });

  test('what a reconnection recovers sounds once', () async {
    final (container, probe) = await alertsContainer(foreground: false);
    final alerts = container.read(sessionAlertsProvider)..catchUp();

    await alerts.deliver(_alert(AlertKind.shopOpened, 'shop:1'));
    await alerts.deliver(_alert(AlertKind.levelGranted, 'level:1'));
    await alerts.deliver(_alert(AlertKind.secretMessage, 'message:1'));

    expect(probe.sounds.cues, [AlertCue.shop]);
    expect(probe.sink.shown, hasLength(3));
  });

  test('game cues play at the game volume and follow their switches', () async {
    final (container, probe) = await alertsContainer(prefs: {AlertPrefs.cue(AlertCue.dice): false});
    final alerts = container.read(sessionAlertsProvider);

    expect(await alerts.playCue(AlertCue.spend), isTrue);
    expect(await alerts.playCue(AlertCue.dice), isFalse);
    container.read(alertSettingsProvider.notifier).setGameSounds(false);
    expect(await alerts.playCue(AlertCue.heal), isFalse);

    expect(probe.sounds.played.single.cue, AlertCue.spend);
    expect(probe.sounds.played.single.volume, closeTo(0.28, 1e-9));
    expect(probe.sink.shown, isEmpty);
  });

  test('a game cue caused by an event joins the burst', () async {
    final (container, probe) = await alertsContainer(foreground: false);
    final alerts = container.read(sessionAlertsProvider);

    await alerts.deliver(_alert(AlertKind.rest, 'rest:1'));
    expect(await alerts.playCue(AlertCue.recover, burst: true), isFalse);
    expect(await alerts.playCue(AlertCue.spend), isTrue);

    expect(probe.sounds.cues, [AlertCue.rest, AlertCue.spend]);
  });
}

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
  campaignId: 'c1',
);

Future<(SessionAlerts, AlertProbe)> _alerts({
  bool foreground = false,
  Map<String, Object> prefs = const {},
}) async {
  SharedPreferences.setMockInitialValues({AlertPrefs.packSounds: true, ...prefs});
  final stored = await SharedPreferences.getInstance();
  final probe = AlertProbe(foreground: foreground);
  final container = ProviderContainer(
    overrides: [...probe.overrides, localPreferencesProvider.overrideWithValue(stored)],
  );
  addTearDown(container.dispose);
  return (container.read(sessionAlertsProvider), probe);
}

void main() {
  test('in the background the pack sound of the campaign replaces the cue', () async {
    final (alerts, probe) = await _alerts();
    probe.packSound = '/cache/pack_sounds/abc';

    await alerts.deliver(_level);

    expect(probe.resolved.single, (campaignId: 'c1', cue: AlertCue.levelUp, elementSound: null));
    expect(probe.sounds.files, ['/cache/pack_sounds/abc']);
    expect(probe.sounds.played, isEmpty);
  });

  test('with pack sounds off nothing is resolved and the built-in cue plays', () async {
    final (alerts, probe) = await _alerts(prefs: {AlertPrefs.packSounds: false});
    probe.packSound = '/cache/pack_sounds/abc';

    await alerts.deliver(_level);
    await alerts.playElementSound('c1', 'echo-bell', cue: AlertCue.activation);

    expect(probe.resolved, isEmpty);
    expect(probe.sounds.files, isEmpty);
    expect(probe.sounds.cues, [AlertCue.levelUp]);
  });

  test('without a pack sound the built-in cue plays', () async {
    final (alerts, probe) = await _alerts();

    await alerts.deliver(_level);

    expect(probe.resolved, hasLength(1));
    expect(probe.sounds.files, isEmpty);
    expect(probe.sounds.cues, [AlertCue.levelUp]);
  });

  test('a pack file that does not play falls back to the built-in cue', () async {
    final (alerts, probe) = await _alerts();
    probe
      ..packSound = '/cache/pack_sounds/broken'
      ..sounds.filesPlay = false;

    await alerts.deliver(_level);

    expect(probe.sounds.files, ['/cache/pack_sounds/broken']);
    expect(probe.sounds.cues, [AlertCue.levelUp]);
    expect(probe.sounds.played.single.volume, 0.7);
  });

  test('with the sound off nothing is resolved', () async {
    final (alerts, probe) = await _alerts(prefs: {AlertPrefs.sound: false});
    probe.packSound = '/cache/pack_sounds/abc';

    await alerts.deliver(_level);

    expect(probe.resolved, isEmpty);
    expect(probe.sounds.files, isEmpty);
    expect(probe.sink.shown, hasLength(1));
  });

  test('an alert without a campaign keeps the built-in cue', () async {
    final (alerts, probe) = await _alerts();

    await alerts.deliver(const SessionAlert(kind: AlertKind.rest, key: 'rest:1', title: 'T'));

    expect(probe.resolved, isEmpty);
    expect(probe.sounds.cues, [AlertCue.rest]);
  });

  test('an element sound resolves with its index first', () async {
    final (alerts, probe) = await _alerts(foreground: true);
    probe.packSound = '/cache/pack_sounds/bell';

    await alerts.playElementSound('c1', 'echo-bell', cue: AlertCue.activation);

    expect(probe.resolved.single, (
      campaignId: 'c1',
      cue: AlertCue.activation,
      elementSound: 'echo-bell',
    ));
    expect(probe.sounds.files, ['/cache/pack_sounds/bell']);
  });
}

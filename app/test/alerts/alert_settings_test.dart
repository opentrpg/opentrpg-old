import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/alerts/session_alerts.dart';
import 'package:opentrpg_core/core/storage/local_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<(ProviderContainer, SharedPreferences)> _container([
  Map<String, Object> values = const {},
]) async {
  SharedPreferences.setMockInitialValues(values);
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [localPreferencesProvider.overrideWithValue(prefs)],
  );
  addTearDown(container.dispose);
  return (container, prefs);
}

void main() {
  test('the defaults follow the recommended list', () async {
    final (container, _) = await _container();
    final settings = container.read(alertSettingsProvider);

    expect(settings.enabled, isTrue);
    expect(settings.sound, isTrue);
    expect(settings.vibration, isTrue);
    expect(settings.volume, 0.7);
    expect(settings.alertSounds, isTrue);
    expect(settings.gameSounds, isTrue);
    expect(settings.gameVolume, 0.4);
    expect(settings.packSounds, isFalse);
    expect(AlertKind.values.every(settings.isOn), isTrue);
    expect(AlertCue.values.every(settings.cueOn), isTrue);
    expect(settings.volumeOf(AlertCue.levelUp), 0.7);
    expect(settings.volumeOf(AlertCue.spend), closeTo(0.28, 1e-9));
  });

  test('each matrix row has its cue and where it notifies', () {
    expect(
      {for (final kind in AlertKind.values) kind: (kind.cue, kind.notify)},
      {
        AlertKind.levelGranted: (AlertCue.levelUp, AlertNotify.always),
        AlertKind.secretMessage: (AlertCue.message, AlertNotify.always),
        AlertKind.requestApproved: (AlertCue.approved, AlertNotify.background),
        AlertKind.requestRejected: (AlertCue.rejected, AlertNotify.background),
        AlertKind.rest: (AlertCue.rest, AlertNotify.always),
        AlertKind.newDay: (AlertCue.rest, AlertNotify.always),
        AlertKind.shopOpened: (AlertCue.shop, AlertNotify.always),
        AlertKind.yourTurn: (AlertCue.turn, AlertNotify.background),
        AlertKind.sessionStarted: (AlertCue.activation, AlertNotify.always),
        AlertKind.removed: (null, AlertNotify.always),
        AlertKind.dmRequest: (AlertCue.request, AlertNotify.background),
      },
    );
  });

  test('the groups decide which cues may sound', () async {
    final (container, _) = await _container({
      AlertPrefs.gameSounds: false,
      AlertPrefs.cue(AlertCue.dice): false,
    });
    final settings = container.read(alertSettingsProvider);

    expect(settings.sounds(AlertCue.levelUp), isTrue);
    expect(settings.sounds(AlertCue.spend), isFalse);
    expect(settings.copyWith(gameSounds: true).sounds(AlertCue.spend), isTrue);
    expect(settings.copyWith(gameSounds: true).sounds(AlertCue.dice), isFalse);
    expect(settings.copyWith(alertSounds: false).sounds(AlertCue.levelUp), isFalse);
  });

  test('every change is stored and read back', () async {
    final (container, prefs) = await _container();
    final controller = container.read(alertSettingsProvider.notifier);

    controller
      ..setEnabled(false)
      ..setSound(false)
      ..setVibration(false)
      ..setVolume(1.5)
      ..setEvent(AlertKind.newDay, false)
      ..setEvent(AlertKind.rest, false)
      ..setGameSounds(false)
      ..setGameVolume(0.2)
      ..setPackSounds(true)
      ..setCue(AlertCue.heal, false);
    await Future<void>.delayed(Duration.zero);

    expect(prefs.getBool(AlertPrefs.enabled), isFalse);
    expect(prefs.getDouble(AlertPrefs.volume), 1.0);
    final again = ProviderContainer(overrides: [localPreferencesProvider.overrideWithValue(prefs)]);
    addTearDown(again.dispose);
    final settings = again.read(alertSettingsProvider);
    expect(settings.enabled, isFalse);
    expect(settings.sound, isFalse);
    expect(settings.vibration, isFalse);
    expect(settings.volume, 1.0);
    expect(settings.isOn(AlertKind.newDay), isFalse);
    expect(settings.isOn(AlertKind.rest), isFalse);
    expect(settings.gameSounds, isFalse);
    expect(settings.gameVolume, 0.2);
    expect(settings.packSounds, isTrue);
    expect(settings.cueOn(AlertCue.heal), isFalse);
  });

  test('the DM events are grouped apart from the player events', () {
    expect(
      [
        for (final kind in AlertKind.values)
          if (kind.forDm) kind,
      ],
      [AlertKind.dmRequest],
    );
  });

  test('the cues use the fixed sound ids', () {
    expect(
      [for (final cue in AlertCue.values) cue.id],
      [
        'level-up',
        'rest',
        'message',
        'request',
        'approved',
        'rejected',
        'turn',
        'shop',
        'activation',
        'dice',
        'spend',
        'recover',
        'damage',
        'heal',
        'down',
        'concentration',
      ],
    );
  });
}

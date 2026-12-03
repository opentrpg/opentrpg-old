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
    expect(
      [
        for (final kind in AlertKind.values)
          if (settings.isOn(kind)) kind,
      ],
      [
        AlertKind.levelGranted,
        AlertKind.rest,
        AlertKind.secretMessage,
        AlertKind.requestResolved,
        AlertKind.shopOpened,
        AlertKind.sessionStarted,
        AlertKind.yourTurn,
        AlertKind.removed,
        AlertKind.dmRequest,
        AlertKind.dmLevelCompleted,
      ],
    );
    expect(alertDefaults.keys, containsAll(AlertKind.values));
  });

  test('every change is stored and read back', () async {
    final (container, prefs) = await _container();
    final controller = container.read(alertSettingsProvider.notifier);

    controller
      ..setEnabled(false)
      ..setSound(false)
      ..setVibration(false)
      ..setVolume(1.5)
      ..setEvent(AlertKind.newDay, true)
      ..setEvent(AlertKind.rest, false);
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
    expect(settings.isOn(AlertKind.newDay), isTrue);
    expect(settings.isOn(AlertKind.rest), isFalse);
  });

  test('the DM events are grouped apart from the player events', () {
    expect(
      [
        for (final kind in AlertKind.values)
          if (kind.forDm) kind,
      ],
      [AlertKind.dmRequest, AlertKind.dmLevelCompleted],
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

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/local_preferences.dart';
import 'alert_cue.dart';
import 'alert_kind.dart';
import 'alert_settings.dart';

class AlertSettingsController extends Notifier<AlertSettings> {
  @override
  AlertSettings build() => readAlertSettings(ref);

  void _flag(String key, bool value) =>
      ref.read(localPreferencesProvider)?.setBool(key, value).ignore();

  double _level(String key, double value) {
    final level = value.clamp(0, 1).toDouble();
    ref.read(localPreferencesProvider)?.setDouble(key, level).ignore();
    return level;
  }

  void setEnabled(bool value) {
    state = state.copyWith(enabled: value);
    _flag(AlertPrefs.enabled, value);
  }

  void setSound(bool value) {
    state = state.copyWith(sound: value);
    _flag(AlertPrefs.sound, value);
  }

  void setVibration(bool value) {
    state = state.copyWith(vibration: value);
    _flag(AlertPrefs.vibration, value);
  }

  void setVolume(double value) => state = state.copyWith(volume: _level(AlertPrefs.volume, value));

  void setAlertSounds(bool value) {
    state = state.copyWith(alertSounds: value);
    _flag(AlertPrefs.alertSounds, value);
  }

  void setGameSounds(bool value) {
    state = state.copyWith(gameSounds: value);
    _flag(AlertPrefs.gameSounds, value);
  }

  void setGameVolume(double value) =>
      state = state.copyWith(gameVolume: _level(AlertPrefs.gameVolume, value));

  void setPackSounds(bool value) {
    state = state.copyWith(packSounds: value);
    _flag(AlertPrefs.packSounds, value);
  }

  void setEvent(AlertKind kind, bool value) {
    state = state.copyWith(events: {...state.events, kind: value});
    _flag(AlertPrefs.event(kind), value);
  }

  void setCue(AlertCue cue, bool value) {
    state = state.copyWith(cues: {...state.cues, cue: value});
    _flag(AlertPrefs.cue(cue), value);
  }
}

final alertSettingsProvider = NotifierProvider<AlertSettingsController, AlertSettings>(
  AlertSettingsController.new,
);

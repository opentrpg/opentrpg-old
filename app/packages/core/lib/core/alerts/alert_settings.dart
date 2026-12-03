import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/local_preferences.dart';
import 'alert_cue.dart';
import 'alert_kind.dart';

export 'alert_settings_controller.dart';

@immutable
class AlertSettings {
  const AlertSettings({
    this.enabled = true,
    this.sound = true,
    this.vibration = true,
    this.volume = 0.7,
    this.alertSounds = true,
    this.gameSounds = true,
    this.gameVolume = 0.4,
    this.packSounds = false,
    this.events = const {},
    this.cues = const {},
  });

  final bool enabled;
  final bool sound;
  final bool vibration;
  final double volume;
  final bool alertSounds;
  final bool gameSounds;
  final double gameVolume;
  final bool packSounds;
  final Map<AlertKind, bool> events;
  final Map<AlertCue, bool> cues;

  bool isOn(AlertKind kind) => events[kind] ?? true;

  bool cueOn(AlertCue cue) => cues[cue] ?? true;

  bool sounds(AlertCue cue) =>
      enabled &&
      sound &&
      switch (cue.group) {
        AlertGroup.alerts => alertSounds,
        AlertGroup.game => gameSounds && cueOn(cue),
      };

  double volumeOf(AlertCue cue) => switch (cue.group) {
    AlertGroup.alerts => volume,
    AlertGroup.game => volume * gameVolume,
  };

  AlertSettings copyWith({
    bool? enabled,
    bool? sound,
    bool? vibration,
    double? volume,
    bool? alertSounds,
    bool? gameSounds,
    double? gameVolume,
    bool? packSounds,
    Map<AlertKind, bool>? events,
    Map<AlertCue, bool>? cues,
  }) => AlertSettings(
    enabled: enabled ?? this.enabled,
    sound: sound ?? this.sound,
    vibration: vibration ?? this.vibration,
    volume: volume ?? this.volume,
    alertSounds: alertSounds ?? this.alertSounds,
    gameSounds: gameSounds ?? this.gameSounds,
    gameVolume: gameVolume ?? this.gameVolume,
    packSounds: packSounds ?? this.packSounds,
    events: events ?? this.events,
    cues: cues ?? this.cues,
  );
}

abstract final class AlertPrefs {
  static const enabled = 'alerts.enabled';
  static const sound = 'alerts.sound';
  static const vibration = 'alerts.vibration';
  static const volume = 'alerts.volume';
  static const alertSounds = 'alerts.group.alerts';
  static const gameSounds = 'alerts.group.game';
  static const gameVolume = 'alerts.gameVolume';
  static const packSounds = 'alerts.group.pack';

  static String event(AlertKind kind) => 'alerts.event.${kind.name}';

  static String cue(AlertCue cue) => 'alerts.cue.${cue.id}';
}

AlertSettings readAlertSettings(Ref ref) {
  final prefs = ref.watch(localPreferencesProvider);
  const defaults = AlertSettings();
  bool flag(String key, bool fallback) => prefs?.getBool(key) ?? fallback;
  double level(String key, double fallback) =>
      (prefs?.getDouble(key) ?? fallback).clamp(0, 1).toDouble();
  return AlertSettings(
    enabled: flag(AlertPrefs.enabled, defaults.enabled),
    sound: flag(AlertPrefs.sound, defaults.sound),
    vibration: flag(AlertPrefs.vibration, defaults.vibration),
    volume: level(AlertPrefs.volume, defaults.volume),
    alertSounds: flag(AlertPrefs.alertSounds, defaults.alertSounds),
    gameSounds: flag(AlertPrefs.gameSounds, defaults.gameSounds),
    gameVolume: level(AlertPrefs.gameVolume, defaults.gameVolume),
    packSounds: flag(AlertPrefs.packSounds, defaults.packSounds),
    events: {for (final kind in AlertKind.values) kind: ?prefs?.getBool(AlertPrefs.event(kind))},
    cues: {for (final cue in AlertCue.values) cue: ?prefs?.getBool(AlertPrefs.cue(cue))},
  );
}

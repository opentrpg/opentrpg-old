import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/local_preferences.dart';
import 'alert_kind.dart';

@immutable
class AlertSettings {
  const AlertSettings({
    this.enabled = true,
    this.sound = true,
    this.vibration = true,
    this.volume = 0.7,
    this.events = const {},
  });

  final bool enabled;
  final bool sound;
  final bool vibration;
  final double volume;
  final Map<AlertKind, bool> events;

  bool isOn(AlertKind kind) => events[kind] ?? kind.defaultOn;

  AlertSettings copyWith({
    bool? enabled,
    bool? sound,
    bool? vibration,
    double? volume,
    Map<AlertKind, bool>? events,
  }) => AlertSettings(
    enabled: enabled ?? this.enabled,
    sound: sound ?? this.sound,
    vibration: vibration ?? this.vibration,
    volume: volume ?? this.volume,
    events: events ?? this.events,
  );
}

abstract final class AlertPrefs {
  static const enabled = 'alerts.enabled';
  static const sound = 'alerts.sound';
  static const vibration = 'alerts.vibration';
  static const volume = 'alerts.volume';

  static String event(AlertKind kind) => 'alerts.event.${kind.name}';
}

class AlertSettingsController extends Notifier<AlertSettings> {
  @override
  AlertSettings build() {
    final prefs = ref.watch(localPreferencesProvider);
    bool flag(String key, bool fallback) => prefs?.getBool(key) ?? fallback;
    const defaults = AlertSettings();
    return AlertSettings(
      enabled: flag(AlertPrefs.enabled, defaults.enabled),
      sound: flag(AlertPrefs.sound, defaults.sound),
      vibration: flag(AlertPrefs.vibration, defaults.vibration),
      volume: (prefs?.getDouble(AlertPrefs.volume) ?? defaults.volume).clamp(0, 1).toDouble(),
      events: {for (final kind in AlertKind.values) kind: ?prefs?.getBool(AlertPrefs.event(kind))},
    );
  }

  void _flag(String key, bool value) =>
      ref.read(localPreferencesProvider)?.setBool(key, value).ignore();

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

  void setVolume(double value) {
    final volume = value.clamp(0, 1).toDouble();
    state = state.copyWith(volume: volume);
    ref.read(localPreferencesProvider)?.setDouble(AlertPrefs.volume, volume).ignore();
  }

  void setEvent(AlertKind kind, bool value) {
    state = state.copyWith(events: {...state.events, kind: value});
    _flag(AlertPrefs.event(kind), value);
  }
}

final alertSettingsProvider = NotifierProvider<AlertSettingsController, AlertSettings>(
  AlertSettingsController.new,
);

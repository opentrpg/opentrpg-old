import 'json_support.dart';
import 'sheet_enums.dart';

enum CounterEvent {
  damageTaken('DamageTaken'),
  damageDealt('DamageDealt'),
  damagePrevented('DamagePrevented');

  const CounterEvent(this.apiValue);
  final String apiValue;

  static CounterEvent? fromApi(Object? value) {
    for (final e in values) {
      if (e.apiValue == value) return e;
    }
    return null;
  }
}

class CounterThreshold {
  const CounterThreshold({required this.at, this.until, this.label, this.active = false});
  factory CounterThreshold.fromJson(Map<String, dynamic> json) => CounterThreshold(
    at: jsonInt(json['at']) ?? 0,
    until: jsonInt(json['until']),
    label: jsonStrOrNull(json['label']),
    active: jsonBool(json['active']),
  );
  final int at;
  final int? until;
  final String? label;
  final bool active;
}

class CharacterCounter {
  const CharacterCounter({
    required this.key,
    required this.name,
    this.value = 0,
    this.max,
    this.sources = const [],
    this.idleRounds,
    this.resetOn = const [],
    this.thresholds = const [],
    this.originalName,
  });
  factory CharacterCounter.fromJson(Map<String, dynamic> json) {
    final reset = jsonMap(json['reset']) ?? const <String, dynamic>{};
    final sources = json['sources'];
    final on = reset['on'];
    return CharacterCounter(
      key: jsonStr(json['key']),
      name: jsonStr(json['name']),
      value: jsonInt(json['value']) ?? 0,
      max: jsonInt(json['max']),
      sources: [
        if (sources is List)
          for (final s in sources) ?CounterEvent.fromApi(s),
      ],
      idleRounds: jsonInt(reset['idleRounds']),
      resetOn: [
        if (on is List)
          for (final o in on) Recharge.fromApi(o),
      ],
      thresholds: jsonObjects(json['thresholds'], CounterThreshold.fromJson),
      originalName: jsonStrOrNull(json['originalName']),
    );
  }

  static const maxValue = 999;

  final String key;
  final String name;
  final int value;
  final int? max;
  final List<CounterEvent> sources;
  final int? idleRounds;
  final List<Recharge> resetOn;
  final List<CounterThreshold> thresholds;
  final String? originalName;

  int get cap => max ?? maxValue;
  bool listensTo(CounterEvent event) => sources.contains(event);
  List<String> get activeLabels => [
    for (final t in thresholds)
      if (t.active && t.label != null) t.label!,
  ];
}

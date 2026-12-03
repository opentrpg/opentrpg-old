import '../ui/breakdown.dart';

enum RequirementState {
  met,
  unmet,

  judged,
  unknown;

  static RequirementState fromWire(Object? value) => switch (value) {
    'met' => met,
    'unmet' => unmet,
    'judged' => judged,
    _ => unknown,
  };
}

class Requirement {
  const Requirement({required this.label, required this.state, this.reason, this.source});

  factory Requirement.fromJson(Map<String, dynamic> json) {
    final state = RequirementState.fromWire(json['state']);
    return Requirement(
      label: _text(json['label']) ?? '',
      state: state,
      reason: state == RequirementState.unmet ? _text(json['reason']) : null,
      source: _text(json['source']),
    );
  }

  final String label;
  final RequirementState state;
  final String? reason;
  final String? source;

  bool get isMet => state == RequirementState.met;
  bool get isUnmet => state == RequirementState.unmet;
}

class ElementUses {
  const ElementUses({
    required this.current,
    required this.max,
    required this.recharge,
    this.rechargeText,
    this.maxBreakdown,
  });

  final int current;
  final int max;
  final String recharge;
  final String? rechargeText;
  final ValueBreakdown? maxBreakdown;

  static ElementUses? maybeFromJson(Object? raw) {
    if (raw is! Map) return null;
    final json = Map<String, dynamic>.from(raw);
    final max = _int(json['max']) ?? 0;
    return ElementUses(
      current: (_int(json['current']) ?? max).clamp(0, max < 0 ? 0 : max),
      max: max,
      recharge: _text(json['recharge']) ?? '',
      rechargeText: _text(json['rechargeText']),
      maxBreakdown: ValueBreakdown.maybeFromJson(json['maxBreakdown']),
    );
  }
}

List<Requirement> requirementsFromJson(Object? raw) => [
  if (raw is List)
    for (final r in raw)
      if (r is Map) Requirement.fromJson(Map<String, dynamic>.from(r)),
];

String? triggerFromJson(Object? raw) {
  final text = _text(raw);
  return text?.replaceAll(RegExp(r'\s+'), ' ');
}

bool isAvailableNow(Iterable<Requirement> requirements) => !requirements.any((r) => r.isUnmet);

String? _text(Object? value) {
  if (value is! String) return null;
  final text = value.trim();
  return text.isEmpty ? null : text;
}

int? _int(Object? value) {
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

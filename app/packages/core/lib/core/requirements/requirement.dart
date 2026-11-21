// Requirements, trigger and uses of an element shown in a card (phase 38,
// ADR 0010). The contract belongs to the core: every game system evaluates
// its own rules on the server and the app only shows the result, so another
// system can use the same widgets without changes.

import '../ui/breakdown.dart';

/// How a requirement stands for the character.
enum RequirementState {
  /// The server evaluated it and the character meets it.
  met,

  /// The server evaluated it and the character does not meet it.
  unmet,

  /// Narrative: only in prose, the DM or the table decides.
  judged,

  /// No data to evaluate it (or no network). Never shown as [unmet].
  unknown;

  /// The state as the server sends it (`met`, `unmet`, `judged`, `unknown`);
  /// anything else is [unknown].
  static RequirementState fromWire(Object? value) => switch (value) {
    'met' => met,
    'unmet' => unmet,
    'judged' => judged,
    _ => unknown,
  };
}

/// One condition of an element (`RequirementDto`): a short Spanish [label]
/// ("Nivel 5", "Fuerza 13 o Destreza 13"), its [state], what the character has
/// when it is unmet ([reason], "Tienes 3") and where it comes from ([source]).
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

/// Uses of an element with limited uses (`ElementUsesDto`): what is left, the
/// maximum with its breakdown and the system id of the recharge.
class ElementUses {
  const ElementUses({
    required this.current,
    required this.max,
    required this.recharge,
    this.maxBreakdown,
  });

  final int current;
  final int max;
  final String recharge;
  final ValueBreakdown? maxBreakdown;

  /// Null when [raw] is not an object.
  static ElementUses? maybeFromJson(Object? raw) {
    if (raw is! Map) return null;
    final json = Map<String, dynamic>.from(raw);
    final max = _int(json['max']) ?? 0;
    return ElementUses(
      current: (_int(json['current']) ?? max).clamp(0, max < 0 ? 0 : max),
      max: max,
      recharge: _text(json['recharge']) ?? '',
      maxBreakdown: ValueBreakdown.maybeFromJson(json['maxBreakdown']),
    );
  }
}

/// The `requirements` of a DTO; empty when absent (older servers) or not a list.
List<Requirement> requirementsFromJson(Object? raw) => [
  if (raw is List)
    for (final r in raw)
      if (r is Map) Requirement.fromJson(Map<String, dynamic>.from(r)),
];

/// The `trigger` of a DTO as one line, or null.
String? triggerFromJson(Object? raw) {
  final text = _text(raw);
  return text?.replaceAll(RegExp(r'\s+'), ' ');
}

/// Usable now: no requirement is unmet (judged and unknown ones do not block).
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

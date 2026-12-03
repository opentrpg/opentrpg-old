String formatModifier(int value) => value >= 0 ? '+$value' : '$value';

int? _int(Object? value) {
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

String _str(Object? value) => value == null ? '' : (value is String ? value : value.toString());

class BreakdownPart {
  const BreakdownPart({required this.source, required this.label, required this.value});

  factory BreakdownPart.fromJson(Map<String, dynamic> json) => BreakdownPart(
    source: _str(json['source']),
    label: _str(json['label']),
    value: _int(json['value']) ?? 0,
  );

  final String source;
  final String label;
  final int value;
}

class ValueBreakdown {
  const ValueBreakdown({this.total = 0, this.parts = const []});

  factory ValueBreakdown.fromJson(Object? raw) {
    if (raw is! Map) return const ValueBreakdown();
    final json = Map<String, dynamic>.from(raw);
    final parts = json['parts'];
    return ValueBreakdown(
      total: _int(json['total']) ?? 0,
      parts: parts is List
          ? [
              for (final p in parts)
                if (p is Map) BreakdownPart.fromJson(Map<String, dynamic>.from(p)),
            ]
          : const [],
    );
  }

  static ValueBreakdown? maybeFromJson(Object? raw) =>
      raw is Map ? ValueBreakdown.fromJson(raw) : null;

  final int total;
  final List<BreakdownPart> parts;

  bool get hasItemOrOverride => parts.any((p) => p.source == 'item' || p.source == 'override');
}

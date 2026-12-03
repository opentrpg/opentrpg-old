DateTime? parseSessionDate(Object? value) => value is String ? DateTime.tryParse(value) : null;

String? nonEmptyText(Object? value) {
  if (value is! String) return null;
  return value.trim().isEmpty ? null : value;
}

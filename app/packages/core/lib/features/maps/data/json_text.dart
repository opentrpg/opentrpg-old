String? textOrNull(Object? value) {
  final text = value?.toString() ?? '';
  return text.isEmpty ? null : text;
}

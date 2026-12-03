String formatWeightLb(double? weight) {
  if (weight == null) return '—';
  final text = weight == weight.roundToDouble() ? weight.toInt().toString() : weight.toString();
  return '$text lb';
}

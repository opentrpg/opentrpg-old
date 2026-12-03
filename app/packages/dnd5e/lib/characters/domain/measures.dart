import 'package:opentrpg_core/l10n/core_l10n.dart';
import 'package:opentrpg_core/l10n/device_locale.dart';

const _cmPerInch = 2.54;
const _kgPerPound = 0.45359237;

String formatHeight(int inches) => '${feetAndInches(inches)} (${(inches * _cmPerInch).round()} cm)';

String formatWeight(int pounds) => '$pounds lb (${(pounds * _kgPerPound).round()} kg)';

String feetAndInches(int inches) => "${inches ~/ 12}' ${inches % 12}\"";

String? formatHeightAndWeight(int? heightInches, int? weightPounds) {
  final parts = [
    if (heightInches != null) formatHeight(heightInches),
    if (weightPounds != null) formatWeight(weightPounds),
  ];
  return parts.isEmpty ? null : parts.join(' · ');
}

int? parseMeasure(String text, {required int min, required int max}) {
  final value = int.tryParse(text.trim());
  return value == null || value < min || value > max ? null : value;
}

String? measureError(
  String text, {
  required int min,
  required int max,
  required String label,
  required String unit,
  CoreLocalizations? l10n,
}) {
  if (text.trim().isEmpty || parseMeasure(text, min: min, max: max) != null) return null;
  final strings = l10n ?? lookupCoreLocalizations(deviceLocale());
  return strings.measuresError(label, min, max, unit);
}

const minHeightInches = 1;
const maxHeightInches = 200;
const minWeightPounds = 1;
const maxWeightPounds = 2000;

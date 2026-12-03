import 'package:opentrpg_core/core/units/measure_units.dart';
import 'package:opentrpg_core/l10n/device_locale.dart';

import '../l10n/dnd5e_l10n.dart';

const metersPerFoot = 0.3;
const kilogramsPerPound = 0.5;

final _distance = RegExp(
  r'(\d{1,3}(?:,\d{3})+|\d+(?:\.\d+)?)[  -](?:feet|foot|ft\.?|pies|pie)(?![A-Za-zÀ-ÿ])',
);
final _weight = RegExp(
  r'(\d{1,3}(?:,\d{3})+|\d+(?:\.\d+)?) ?(?:lbs?\.?|pounds?|libras?)(?![A-Za-zÀ-ÿ])',
);

Dnd5eLocalizations get _l => lookupDnd5eLocalizations(deviceLocale());

double feetToMeters(num feet) => (feet * metersPerFoot * 2).round() / 2;

double poundsToKilograms(num pounds) => pounds * kilogramsPerPound;

String measureNumber(num value) {
  final rounded = (value * 100).round() / 100;
  final text = rounded == rounded.roundToDouble() ? rounded.toInt().toString() : rounded.toString();
  return deviceLocale().languageCode == 'es' ? text.replaceAll('.', ',') : text;
}

String formatFeet(num feet) => usesMetric
    ? _l.measureMeters(measureNumber(feetToMeters(feet)))
    : _l.measureFeet(measureNumber(feet));

String formatFeetRange(num normal, num? long) {
  if (long == null) return formatFeet(normal);
  return usesMetric
      ? _l.measureMeters(
          '${measureNumber(feetToMeters(normal))}/${measureNumber(feetToMeters(long))}',
        )
      : _l.measureFeet('${measureNumber(normal)}/${measureNumber(long)}');
}

String weightAmount(num pounds) => measureNumber(usesMetric ? poundsToKilograms(pounds) : pounds);

String formatPounds(num pounds) =>
    usesMetric ? _l.measureKilograms(weightAmount(pounds)) : _l.measurePounds(weightAmount(pounds));

num _parse(String text) => num.parse(text.replaceAll(',', ''));

String convertMeasures(String text) {
  if (!usesMetric) return text;
  return text
      .replaceAllMapped(_distance, (m) => formatFeet(_parse(m[1]!)))
      .replaceAllMapped(_weight, (m) => formatPounds(_parse(m[1]!)));
}

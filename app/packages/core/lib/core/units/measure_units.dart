import 'package:flutter/widgets.dart';

import '../../l10n/device_locale.dart';

enum MeasureUnits { metric, imperial }

MeasureUnits? _chosen;

MeasureUnits defaultMeasureUnits([String? language]) =>
    (language ?? deviceLocale().languageCode) == 'es' ? MeasureUnits.metric : MeasureUnits.imperial;

MeasureUnits measureUnits({String? language}) => _chosen ?? defaultMeasureUnits(language);

bool get usesMetric => measureUnits() == MeasureUnits.metric;

void applyMeasureUnits(MeasureUnits? chosen) => _chosen = chosen;

void rebuildForMeasureUnits(BuildContext context) {
  void rebuild(Element element) {
    element.markNeedsBuild();
    element.visitChildren(rebuild);
  }

  (context as Element).visitChildren(rebuild);
}

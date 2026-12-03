import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/units/measure_units.dart';
import 'package:opentrpg_core/features/settings/data/appearance_controller.dart';
import 'package:opentrpg_dnd5e/ui/measure_format.dart';

import 'appearance_fixtures.dart';

void main() {
  tearDown(() => applyMeasureUnits(null));

  test('metric by default in Spanish, imperial otherwise', () {
    expect(defaultMeasureUnits('es'), MeasureUnits.metric);
    expect(defaultMeasureUnits('en'), MeasureUnits.imperial);
    expect(measureUnits(), MeasureUnits.imperial);
  });

  test('imperial keeps feet and pounds', () {
    expect(formatFeet(30), '30 ft');
    expect(formatFeetRange(80, 320), '80/320 ft');
    expect(formatPounds(12.5), '12.5 lb');
    expect(convertMeasures('darkvision 60 ft.'), 'darkvision 60 ft.');
  });

  test('metric turns 5 ft into 1.5 m and a pound into half a kilogram', () {
    applyMeasureUnits(MeasureUnits.metric);
    expect(formatFeet(5), '1.5 m');
    expect(formatFeet(30), '9 m');
    expect(formatFeet(25), '7.5 m');
    expect(formatFeetRange(80, 320), '24/96 m');
    expect(formatPounds(12.5), '6.25 kg');
    expect(weightAmount(240), '120');
    expect(convertMeasures('darkvision 60 ft., blindsight 10 feet'), 'darkvision 18 m, blindsight 3 m');
    expect(convertMeasures('Self (15-foot cone)'), 'Self (4.5 m cone)');
    expect(convertMeasures('1,000 feet'), '300 m');
    expect(convertMeasures('a 2 lb. flask'), 'a 1 kg flask');
    expect(convertMeasures('1 mile'), '1 mile');
  });

  testWidgets('the units are chosen in Customization and stored', (tester) async {
    final prefs = await appearancePrefs();
    await pumpAppearancePage(tester, prefs);

    expect(selectedSegments<MeasureUnits>(tester, 'appearance-units'), {MeasureUnits.imperial});
    await tester.ensureVisible(find.byKey(const Key('appearance-units-metric')));
    await tapAppearance(tester, 'appearance-units-metric');

    expect(selectedSegments<MeasureUnits>(tester, 'appearance-units'), {MeasureUnits.metric});
    expect(prefs.getString(unitsKey), 'metric');
  });
}

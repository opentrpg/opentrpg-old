import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';

import 'helpers/theme_helpers.dart';

Future<void> _pump(WidgetTester tester, AppStyleKind kind, Widget child) =>
    tester.pumpWidget(themed(AppTheme.dark(style: AppStyle(kind: kind)), Center(child: child)));

List<P> _painters<P extends CustomPainter>(WidgetTester tester) => tester
    .widgetList<CustomPaint>(find.byType(CustomPaint))
    .map((p) => p.painter)
    .whereType<P>()
    .toList();

void main() {
  group('UseMarkers', () {
    testWidgets('Notebook draws N boxes and crosses the spent ones', (tester) async {
      final taps = <int>[];
      await _pump(
        tester,
        AppStyleKind.notebook,
        UseMarkers(total: 6, spent: 2, color: AppTokens.dark.arcane, onMarkerTap: taps.add),
      );
      final markers = _painters<UseMarkerPainter>(tester);
      expect(markers, hasLength(6));
      expect(markers.every((m) => m.shape == UseMarkerShape.crossedBox), isTrue);
      expect(markers.where((m) => m.spent), hasLength(2));
      expect(markers.take(4).any((m) => m.spent), isFalse);
      expect(markers.first.color, AppTokens.dark.arcane);
      await tester.tap(find.byType(CustomPaint).last);
      expect(taps, [5]);
    });

    testWidgets('Signage draws dots: filled available, rings spent', (tester) async {
      await _pump(tester, AppStyleKind.signage, const UseMarkers(total: 3, spent: 1));
      final markers = _painters<UseMarkerPainter>(tester);
      expect(markers.map((m) => (m.shape, m.spent)), [
        (UseMarkerShape.dot, false),
        (UseMarkerShape.dot, false),
        (UseMarkerShape.dot, true),
      ]);
      expect(markers.first.color, AppTokens.dark.bone);
    });
  });

  group('HpMeter', () {
    testWidgets('Notebook is a row of 20 boxes', (tester) async {
      await _pump(tester, AppStyleKind.notebook, const HpMeter(current: 56, max: 86));
      final meter = _painters<HpMeterPainter>(tester).single;
      expect(meter.display, HpDisplay.boxes);
      expect(meter.boxes, 20);
      expect(meter.filled, 13);
      expect(meter.color, AppTokens.dark.moss);
    });

    testWidgets('Signage is a continuous bar', (tester) async {
      await _pump(
        tester,
        AppStyleKind.signage,
        HpMeter(current: 43, max: 86, color: AppTokens.dark.blood),
      );
      final meter = _painters<HpMeterPainter>(tester).single;
      expect(meter.display, HpDisplay.bar);
      expect(meter.fraction, 0.5);
      expect(meter.color, AppTokens.dark.blood);
      expect(meter.track, AppTokens.dark.rune);
    });

    test('boxes keep the remainder visible', () {
      expect(HpMeter.boxesFor(8), 8);
      expect(HpMeter.boxesFor(200), 20);
      expect(HpMeter.filledBoxes(1, 200), 1);
      expect(HpMeter.filledBoxes(199, 200), 19);
      expect(HpMeter.filledBoxes(200, 200), 20);
      expect(HpMeter.filledBoxes(0, 200), 0);
    });
  });

  group('RowIcon', () {
    BoxDecoration decoration(WidgetTester tester) =>
        tester.widget<Container>(find.byType(Container).last).decoration! as BoxDecoration;

    testWidgets('Notebook is a thin outlined square with the icon in the meaning', (tester) async {
      await _pump(
        tester,
        AppStyleKind.notebook,
        RowIcon(AppIcons.sparkles, color: AppTokens.dark.arcane),
      );
      expect(decoration(tester).color, isNull);
      expect((decoration(tester).border! as Border).top.color, AppTokens.dark.rune);
      expect(tester.widget<AppIcon>(find.byType(AppIcon)).color, AppTokens.dark.arcane);
    });

    testWidgets('Signage fills the square with the meaning', (tester) async {
      await _pump(
        tester,
        AppStyleKind.signage,
        RowIcon(AppIcons.sparkles, color: AppTokens.dark.arcane),
      );
      expect(decoration(tester).color, AppTokens.dark.arcane);
      expect(decoration(tester).border, isNull);
      expect(tester.widget<AppIcon>(find.byType(AppIcon)).color, AppTokens.dark.obsidian);
    });
  });
}

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';

import 'helpers/theme_helpers.dart';

Future<void> _pump(WidgetTester tester, AppStyleKind kind, Widget child) =>
    tester.pumpWidget(themed(AppTheme.dark(style: AppStyle(kind: kind)), child));

Material _cardMaterial(WidgetTester tester) => tester.widget<Material>(
  find.descendant(of: find.byType(StyledCard), matching: find.byType(Material)).first,
);

void main() {
  const t = AppTokens.dark;

  group('StyledCard', () {
    testWidgets('Notebook is a frame without fill and 3 px corners', (tester) async {
      await _pump(tester, AppStyleKind.notebook, const StyledCard(child: Text('a')));
      final material = _cardMaterial(tester);
      final shape = material.shape! as RoundedRectangleBorder;
      expect(material.color, Colors.transparent);
      expect(shape.side.style, BorderStyle.solid);
      expect(shape.borderRadius, BorderRadius.circular(3));
    });

    testWidgets('Signage is filled with the raised surface, no outline', (tester) async {
      await _pump(tester, AppStyleKind.signage, const StyledCard(child: Text('a')));
      final material = _cardMaterial(tester);
      final shape = material.shape! as RoundedRectangleBorder;
      expect(material.color, t.stoneRaised);
      expect(shape.side, BorderSide.none);
      expect(shape.borderRadius, BorderRadius.circular(12));
    });

    for (final kind in AppStyleKind.values) {
      testWidgets('${kind.name}: a stripe paints a start edge on the raised surface', (
        tester,
      ) async {
        var taps = 0;
        await _pump(
          tester,
          kind,
          StyledCard(stripe: t.oldGold, onTap: () => taps++, child: const Text('a')),
        );
        final material = _cardMaterial(tester);
        expect(material.color, t.stoneRaised);
        expect((material.shape! as StripeBorder).stripe, t.oldGold);
        await tester.tap(find.text('a'));
        expect(taps, 1);
      });
    }
  });

  group('SectionHeader', () {
    testWidgets('Notebook writes small caps and keeps the label for readers', (tester) async {
      await _pump(tester, AppStyleKind.notebook, const SectionHeader('Actions'));
      final text = tester.widget<Text>(find.text('ACTIONS'));
      expect(text.semanticsLabel, 'Actions');
      expect(text.style!.fontSize, 12);
      expect(text.style!.letterSpacing, 0.6);
      expect(text.style!.color, t.boneMuted);
    });

    testWidgets('Signage keeps sentence case, larger and in the text colour', (tester) async {
      await _pump(tester, AppStyleKind.signage, const SectionHeader('Actions'));
      final text = tester.widget<Text>(find.text('Actions'));
      expect(text.style!.fontSize, 16);
      expect(text.style!.color, t.bone);
    });
  });

  group('BigNumber', () {
    for (final (kind, size) in [(AppStyleKind.notebook, 36.0), (AppStyleKind.signage, 56.0)]) {
      testWidgets('${kind.name} draws the number at $size', (tester) async {
        await _pump(tester, kind, const BigNumber('56', unit: '/ 86'));
        expect(tester.widget<Text>(find.text('56')).style!.fontSize, size);
        expect(tester.widget<Text>(find.text('/ 86')).style!.color, t.boneMuted);
      });
    }
  });

  group('StyleBackground', () {
    testWidgets('Notebook paints the 16 px faint grid', (tester) async {
      await _pump(tester, AppStyleKind.notebook, const StyleBackground(child: SizedBox()));
      final grid = tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((p) => p.painter)
          .whereType<StyleGridPainter>()
          .single;
      expect(grid.spacing, 16);
      expect(grid.color, StyleBackground.gridColor(t));
    });

    testWidgets('Signage paints nothing but the page', (tester) async {
      await _pump(tester, AppStyleKind.signage, const StyleBackground(child: SizedBox()));
      final painters = tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((p) => p.painter)
          .whereType<StyleGridPainter>();
      expect(painters, isEmpty);
    });
  });

  test('Material themes take radius and fill from the style', () {
    final notebook = AppTheme.dark();
    final signage = AppTheme.dark(style: const AppStyle(kind: AppStyleKind.signage));
    RoundedRectangleBorder card(ThemeData theme) =>
        theme.cardTheme.shape! as RoundedRectangleBorder;
    expect(notebook.cardTheme.color, Colors.transparent);
    expect(card(notebook).borderRadius, BorderRadius.circular(3));
    expect(signage.cardTheme.color, t.stoneRaised);
    expect(card(signage).borderRadius, BorderRadius.circular(12));
    OutlinedBorder button(ThemeData theme) => theme.outlinedButtonTheme.style!.shape!.resolve({})!;
    expect((button(notebook) as RoundedRectangleBorder).borderRadius, BorderRadius.circular(3));
    expect((button(signage) as RoundedRectangleBorder).borderRadius, BorderRadius.circular(10));
    final chip = notebook.chipTheme.shape! as RoundedRectangleBorder;
    expect(chip.borderRadius, BorderRadius.circular(3));
    final field = notebook.inputDecorationTheme.border! as OutlineInputBorder;
    expect(field.borderRadius, BorderRadius.circular(3));
  });
}

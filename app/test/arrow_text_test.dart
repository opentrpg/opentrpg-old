import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_core/core/ui/arrow_text.dart';

/// The "from → to" texts draw their arrow as the project's icon, in the
/// colour and size of the text, instead of a glyph the bundled faces lack.
void main() {
  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark(),
      home: Scaffold(body: Center(child: child)),
    ),
  );

  testWidgets('la flecha es un AppIcon del color y el tamaño del texto', (tester) async {
    const style = TextStyle(fontSize: 18, color: Color(0xFF3366CC));
    await pump(tester, const ArrowText('Fuerza 15 (+2) → 17 (+3)', style: style));

    final icon = tester.widget<AppIcon>(find.byType(AppIcon));
    expect(icon.icon, AppIcons.arrowRight);
    expect(icon.color, style.color);
    expect(icon.size, 18);
    final rich = tester.widget<RichText>(find.byType(RichText).first);
    final plain = rich.text.toPlainText(includePlaceholders: false);
    expect(plain, 'Fuerza 15 (+2)  17 (+3)');
    expect(plain, isNot(contains(textArrow)));
  });

  testWidgets('sin el color del estilo toma el del texto que la rodea', (tester) async {
    await pump(tester, const ArrowText('Nivel 3 → 4'));
    final context = tester.element(find.byType(ArrowText));
    expect(
      tester.widget<AppIcon>(find.byType(AppIcon)).color,
      DefaultTextStyle.of(context).style.color,
    );
  });

  testWidgets('sin flecha es un texto normal', (tester) async {
    await pump(tester, const ArrowText('Nueva clase · nivel 1'));
    expect(find.byType(AppIcon), findsNothing);
    expect(find.text('Nueva clase · nivel 1'), findsOneWidget);
  });
}

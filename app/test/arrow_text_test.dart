import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_core/core/ui/arrow_text.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark(),
      home: Scaffold(body: Center(child: child)),
    ),
  );

  testWidgets('the arrow is an AppIcon with the text colour and size', (tester) async {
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

  testWidgets('without the style colour it takes the one of the surrounding text', (tester) async {
    await pump(tester, const ArrowText('Nivel 3 → 4'));
    final context = tester.element(find.byType(ArrowText));
    expect(
      tester.widget<AppIcon>(find.byType(AppIcon)).color,
      DefaultTextStyle.of(context).style.color,
    );
  });

  testWidgets('without an arrow it is plain text', (tester) async {
    await pump(tester, const ArrowText('Nueva clase · nivel 1'));
    expect(find.byType(AppIcon), findsNothing);
    expect(find.text('Nueva clase · nivel 1'), findsOneWidget);
  });
}

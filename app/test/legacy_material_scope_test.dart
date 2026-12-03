import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/ui/legacy_material_scope.dart';
import 'package:opentrpg_core/core/ui/markdown_view.dart';
import 'package:opentrpg_core/l10n/core_l10n.dart';

void main() {
  final theme = ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00897B)));

  Widget app(Widget home) => MaterialApp(
    theme: theme,
    locale: const Locale('es'),
    supportedLocales: CoreLocalizations.supportedLocales,
    localizationsDelegates: coreLocalizationsDelegates,
    home: Scaffold(body: home),
  );

  testWidgets('legacy subtree sees the app colours', (tester) async {
    late Color primary;
    await tester.pumpWidget(
      app(
        LegacyMaterialScope(
          child: Builder(
            builder: (context) {
              primary = LegacyMaterialScope.themeOf(context).colorScheme.primary;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    expect(primary, theme.colorScheme.primary);
  });

  testWidgets('markdown renders under the material_ui app', (tester) async {
    await tester.pumpWidget(app(const MarkdownView(data: '# Title\n\nSome *text*.')));
    expect(tester.takeException(), isNull);
    expect(find.text('Title'), findsOneWidget);
  });

  testWidgets('host delegates give Spanish material texts', (tester) async {
    late MaterialLocalizations strings;
    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) {
            strings = MaterialLocalizations.of(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(strings.okButtonLabel, isNot('OK'));
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/catalog/content_original.dart';
import 'package:opentrpg_core/core/ui/detail_widgets.dart';
import 'package:opentrpg_core/l10n/core_l10n.dart';

Widget _app(Widget child) => MaterialApp(
  localizationsDelegates: coreLocalizationsDelegates,
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

const _original = ContentOriginal(
  language: 'en',
  fields: {
    'name': 'Lamp Moth',
    'description': ['It loves **light**.', '| Roll | Effect |', '|---|---|', '| 1 | Glow |'],
    'trigger': 'When a *lamp* is lit',
  },
);

void main() {
  test('ContentOriginal reads the server original', () {
    final original = ContentOriginal.fromJson({
      'language': 'en',
      'name': 'Lamp Moth',
      'subtype': 'insect',
      'description': ['It loves light.'],
    })!;
    expect(
      (original.language, original.name, original.text('subtype')),
      ('en', 'Lamp Moth', 'insect'),
    );
    expect(original.paragraphs('description'), ['It loves light.']);
    expect(original.paragraphs('body'), isEmpty);
    expect(ContentOriginal.fromJson(null), isNull);
    expect(contentLanguageOf({'language': 'es'}), 'es');
  });

  testWidgets('the toggle shows and hides the original paragraphs', (tester) async {
    await tester.pumpWidget(
      _app(
        const OriginalText(shown: ['Le gusta la luz.'], original: _original, field: 'description'),
      ),
    );
    expect(find.text('Show original'), findsOneWidget);
    expect(find.byKey(const Key('original-text')), findsNothing);

    await tester.tap(find.byKey(const Key('original-text-toggle')));
    await tester.pumpAndSettle();
    expect(find.text('Hide original'), findsOneWidget);
    expect(find.text('It loves light.'), findsOneWidget);
    expect(find.textContaining('**'), findsNothing);
    expect(find.text('Glow'), findsOneWidget);

    await tester.tap(find.byKey(const Key('original-text-toggle')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('original-text')), findsNothing);
  });

  testWidgets('a plain original renders as plain text', (tester) async {
    await tester.pumpWidget(
      _app(
        const OriginalText(
          shown: ['Cuando se enciende una lámpara'],
          original: _original,
          field: 'trigger',
          rich: false,
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('original-text-toggle')));
    await tester.pumpAndSettle();
    expect(find.text('When a *lamp* is lit'), findsOneWidget);
  });

  testWidgets('nothing shows without an original or when it is the same text', (tester) async {
    await tester.pumpWidget(
      _app(
        const Column(
          children: [
            OriginalText(shown: ['Same.'], original: null, field: 'description'),
            OriginalText(
              shown: ['Same.'],
              original: ContentOriginal(
                language: 'en',
                fields: {
                  'description': ['Same.'],
                },
              ),
              field: 'description',
            ),
          ],
        ),
      ),
    );
    expect(find.byKey(const Key('original-text-toggle')), findsNothing);
  });

  testWidgets('NameWithOriginal dims the original only when it differs', (tester) async {
    await tester.pumpWidget(
      _app(
        const Column(
          children: [
            NameWithOriginal('Polilla de lámpara', original: 'Lamp Moth'),
            NameWithOriginal('Lamp Moth', original: 'Lamp Moth'),
          ],
        ),
      ),
    );
    expect(find.text('Lamp Moth'), findsNWidgets(2));
    expect(find.byKey(const Key('original-name-suffix')), findsOneWidget);
    final suffix = tester.widget<Text>(find.byKey(const Key('original-name-suffix')));
    expect(suffix.data, 'Lamp Moth');
    expect(suffix.style?.fontStyle, FontStyle.italic);
  });
}

import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/ui/detail_text.dart';
import 'package:opentrpg_core/core/ui/text_format.dart';
import 'package:opentrpg_core/l10n/core_l10n.dart';

Widget _app(Widget child) => MaterialApp(
  localizationsDelegates: coreLocalizationsDelegates,
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

List<TextSpan> _spans(WidgetTester tester) {
  final spans = <TextSpan>[];
  final selectable = find.byWidgetPredicate((w) => w.runtimeType.toString() == 'SelectableText');
  for (final widget in tester.widgetList(selectable)) {
    ((widget as dynamic).textSpan as TextSpan?)?.visitChildren((span) {
      if (span is TextSpan) spans.add(span);
      return true;
    });
  }
  return spans;
}

TextSpan _span(WidgetTester tester, String text) =>
    _spans(tester).firstWhere((s) => s.text == text);

void main() {
  testWidgets('bold and italic render as styled spans without the marks', (tester) async {
    await tester.pumpWidget(_app(Paragraphs(const ['The lantern burns **steady** and *soft*.'])));

    expect(_span(tester, 'steady').style?.fontWeight, FontWeight.bold);
    expect(_span(tester, 'soft').style?.fontStyle, FontStyle.italic);
    expect(find.textContaining('**'), findsNothing);
    expect(find.text('The lantern burns steady and soft.'), findsOneWidget);
  });

  testWidgets('bullet and numbered entries render as lists', (tester) async {
    await tester.pumpWidget(
      _app(Paragraphs(const ['- Amber glow', '- Pale glow', 'Then:', '1. Light it', '2. Wait'])),
    );

    expect(find.text('•'), findsNWidgets(2));
    expect(find.text('1.'), findsOneWidget);
    expect(find.text('2.'), findsOneWidget);
    expect(find.text('Light it'), findsOneWidget);
    expect(find.textContaining('- Amber'), findsNothing);
  });

  testWidgets('row per entry tables keep a link inside a cell', (tester) async {
    final taps = <String>[];
    await tester.pumpWidget(
      _app(
        Paragraphs(const [
          'Roll on the table.',
          '| Roll | Color |',
          '| --- | --- |',
          '| 1 | Amber |',
          '| 2 | [[spell:sample-glow|Sample Glow]] |',
        ], onCatalogLink: (context, type, index) => taps.add('$type/$index')),
      ),
    );

    final table = tester.widget<Table>(find.byType(Table));
    expect(table.children, hasLength(3));
    expect(table.children.every((row) => row.children.length == 2), isTrue);
    expect(find.text('Amber'), findsOneWidget);
    expect(find.text('Sample Glow'), findsOneWidget);
    (_span(tester, 'Sample Glow').recognizer! as TapGestureRecognizer).onTap!();
    expect(taps, ['spell/sample-glow']);
  });

  testWidgets('a link without label shows its index and taps through the hook', (tester) async {
    final taps = <(String, String)>[];
    await tester.pumpWidget(
      _app(
        Paragraphs.text(
          'You are [[condition:dazed]] now.',
          onCatalogLink: (context, type, index) => taps.add((type, index)),
        ),
      ),
    );

    (_span(tester, 'dazed').recognizer! as TapGestureRecognizer).onTap!();
    expect(taps, [('condition', 'dazed')]);
    expect(find.textContaining('[['), findsNothing);
  });

  testWidgets('headings and html stay as text', (tester) async {
    await tester.pumpWidget(
      _app(Paragraphs(const ['# Not a title', 'A <b>loud</b> tag.', 'First line\nSecond line'])),
    );

    expect(find.text('# Not a title'), findsOneWidget);
    expect(find.text('A <b>loud</b> tag.'), findsOneWidget);
    expect(find.text('First line\nSecond line'), findsOneWidget);
  });

  test('entries group into tables, lists and paragraphs like the server', () {
    expect(
      joinRichText(['A', '| a |', '| - |', '- x', '- y', 'B']),
      'A\n\n| a |\n| - |\n\n- x\n- y\n\nB',
    );
    expect(catalogLinkOf('catalog:feat/sample-keen-ear'), (type: 'feat', index: 'sample-keen-ear'));
    expect(catalogLinkOf('lore:old-mill'), isNull);
  });
}

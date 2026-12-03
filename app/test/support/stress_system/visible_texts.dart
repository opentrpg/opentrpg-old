import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

final forbiddenTexts = <String, RegExp>{
  for (final word in [
    r'\bhp\b',
    'hit points',
    r'\bd20\b',
    r'\bgp\b',
    'gold',
    r'\bdm\b',
    'dungeon master',
    'attune',
    'short rest',
    'long rest',
    'advantage',
    'critical',
    'fumble',
    'death save',
    'spell',
    'level',
    'dungeons',
  ])
    word: RegExp(word, caseSensitive: false),
};

List<String> visibleTexts() => [
  for (final element in find.byType(RichText, skipOffstage: false).evaluate())
    (element.widget as RichText).text.toPlainText(),
  for (final element in find.byType(EditableText, skipOffstage: false).evaluate())
    (element.widget as EditableText).controller.text,
];

List<String> forbiddenFound() => [
  for (final text in visibleTexts())
    for (final MapEntry(:key, :value) in forbiddenTexts.entries)
      if (value.hasMatch(text)) '$key in "$text"',
];

void expectGenericScreen(WidgetTester tester, String step) {
  expect(tester.takeException(), isNull, reason: step);
  expect(forbiddenFound(), isEmpty, reason: step);
}

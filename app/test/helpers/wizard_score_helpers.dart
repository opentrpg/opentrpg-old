import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const typedEights = {'str': 8, 'dex': 8, 'con': 8, 'int': 8, 'wis': 8, 'cha': 8};

Future<void> typeWizardScores(WidgetTester tester, [Map<String, int> scores = typedEights]) async {
  for (final e in scores.entries) {
    final field = find.byKey(Key('wizard-manual-${e.key}'));
    await tester.ensureVisible(field);
    await tester.enterText(field, '${e.value}');
  }
  await tester.pumpAndSettle();
}

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> openCombatSection(WidgetTester tester, String section) async {
  await tester.tap(find.byKey(Key('combat-tab-$section')));
  await tester.pumpAndSettle();
}

Future<void> openHpSheet(WidgetTester tester) async {
  await tester.pumpAndSettle();
  final adjust = find.byKey(const Key('hp-adjust'));
  if (adjust.evaluate().isEmpty) return;
  await tester.tap(adjust);
  await tester.pumpAndSettle();
}

import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';

void expectIconBefore(WidgetTester tester, Finder icon, Finder text, {AppIcons? expected}) {
  expect(icon, findsOneWidget);
  expect(text, findsOneWidget);
  expect(tester.getRect(icon).right, lessThanOrEqualTo(tester.getRect(text).left));
  if (expected != null) {
    final glyph = find.descendant(of: icon, matching: find.byType(AppIcon), matchRoot: true);
    expect(tester.widget<AppIcon>(glyph.first).icon, expected);
  }
}

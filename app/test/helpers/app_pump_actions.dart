import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> revealProfileItem(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find.descendant(
      of: find.byKey(const Key('profile-list')),
      matching: find.byType(Scrollable),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> openGeneralSection(WidgetTester tester, String section) async {
  final card = find.byKey(Key('general-$section'));
  await tester.ensureVisible(card);
  await tester.pumpAndSettle();
  await tester.tap(card);
  await tester.pumpAndSettle();
}

Future<void> openDetailTab(WidgetTester tester, String tabKey) async {
  final main = find.byKey(const Key('tab-detail'));
  await tester.tap(
    main.evaluate().isNotEmpty ? main : find.byKey(const Key('player-subview-detail')),
  );
  await tester.pumpAndSettle();
  final tab = find.byKey(Key(tabKey));
  await tester.ensureVisible(tab);
  await tester.pumpAndSettle();
  await tester.tap(tab);
  await tester.pumpAndSettle();
}

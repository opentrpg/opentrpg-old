import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../app/test/helpers/app_pump.dart';

const _desktop = Size(1400, 900);

Future<void> _pump(WidgetTester tester, {String location = '/'}) =>
    pumpRealApp(tester, location: location, size: _desktop, desktop: true);

String _label(WidgetTester tester, int index) =>
    tester.widget<Text>(find.byKey(Key('desktop-tab-label-$index'))).data!;

Finder _tabs() => find.byWidgetPredicate(
  (w) =>
      w.key is ValueKey<String> &&
      (w.key! as ValueKey<String>).value.startsWith('desktop-tab-label-'),
);

Future<void> _ctrl(WidgetTester tester, LogicalKeyboardKey key, {bool shift = false}) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
  if (shift) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyEvent(key);
  if (shift) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('on the PC: sidebar and tabs instead of the phone bars', (tester) async {
    await _pump(tester);

    expect(find.byKey(const Key('desktop-shell')), findsOneWidget);
    expect(find.byKey(const Key('desktop-sidebar')), findsOneWidget);
    expect(find.byKey(const Key('app-nav-rail')), findsNothing);
    expect(find.byKey(const Key('app-nav-bar')), findsNothing);
    expect(_label(tester, 0), 'Campaigns');
  });

  testWidgets('a click opens in the front tab; Ctrl + click, in a new one', (tester) async {
    await _pump(tester);

    await tester.tap(find.byKey(const Key('desktop-nav-compendium')));
    await tester.pumpAndSettle();
    expect(_tabs(), findsOneWidget);
    expect(_label(tester, 0), 'Codex');

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.tap(find.byKey(const Key('desktop-nav-dice')));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(_tabs(), findsNWidgets(2));
    expect(_label(tester, 1), 'Dice');
    expect(_label(tester, 0), 'Codex');

    await tester.tap(find.byKey(const Key('desktop-nav-profile')), buttons: kMiddleMouseButton);
    await tester.pumpAndSettle();
    expect(_tabs(), findsNWidgets(3));
    expect(_label(tester, 2), 'Profile');
  });

  testWidgets('right click offers to open in a new tab', (tester) async {
    await _pump(tester);

    await tester.tap(find.byKey(const Key('desktop-nav-dice')), buttons: kSecondaryMouseButton);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('desktop-nav-new-tab')));
    await tester.pumpAndSettle();

    expect(_tabs(), findsNWidgets(2));
    expect(_label(tester, 0), 'Campaigns');
    expect(_label(tester, 1), 'Dice');
  });

  testWidgets('Ctrl+T, Ctrl+W, Ctrl+Tab and Ctrl+1 handle the tabs', (tester) async {
    await _pump(tester);
    await tester.tap(find.byKey(const Key('desktop-nav-dice')));
    await tester.pumpAndSettle();

    await _ctrl(tester, LogicalKeyboardKey.keyT);
    expect(_tabs(), findsNWidgets(2));
    expect(_label(tester, 1), 'Campaigns');

    await _ctrl(tester, LogicalKeyboardKey.digit1);
    await tester.tap(find.byKey(const Key('desktop-nav-compendium')));
    await tester.pumpAndSettle();
    expect(_label(tester, 0), 'Codex');
    expect(_label(tester, 1), 'Campaigns');

    await _ctrl(tester, LogicalKeyboardKey.tab);
    await _ctrl(tester, LogicalKeyboardKey.keyW);
    expect(_tabs(), findsOneWidget);
    expect(_label(tester, 0), 'Codex');

    await tester.tap(find.byKey(const Key('desktop-tab-close-0')));
    await tester.pumpAndSettle();
    expect(_tabs(), findsOneWidget);
    expect(_label(tester, 0), 'Campaigns');
  });

  testWidgets('the sidebar shows the sections of the campaign in use', (tester) async {
    await _pump(tester, location: '/campaigns/c1/dm');

    expect(
      tester.widget<Text>(find.byKey(const Key('desktop-campaign-name'))).data,
      'La Mina Perdida',
    );
    expect(_label(tester, 0), 'DM table');
    expect(find.byKey(const Key('campaign-mode-rail')), findsNothing);
    expect(find.byKey(const Key('campaign-home')), findsNothing);

    await tester.tap(find.byKey(const Key('desktop-nav-members')));
    await tester.pumpAndSettle();
    expect(_label(tester, 0), 'Members');

    await tester.tap(find.byKey(const Key('desktop-nav-sessions')));
    await tester.pumpAndSettle();
    expect(_label(tester, 0), 'Sessions');
  });

  testWidgets('Ctrl+B folds the sidebar to its icons', (tester) async {
    await _pump(tester);
    expect(tester.getSize(find.byKey(const Key('desktop-sidebar'))).width, 248);

    await _ctrl(tester, LogicalKeyboardKey.keyB);
    expect(tester.getSize(find.byKey(const Key('desktop-sidebar'))).width, 64);

    await tester.tap(find.byKey(const Key('desktop-nav-fold')));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byKey(const Key('desktop-sidebar'))).width, 248);
  });
}

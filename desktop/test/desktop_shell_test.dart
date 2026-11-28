import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../app/test/helpers/app_pump.dart';

const _desktop = Size(1400, 900);

Future<void> _pump(WidgetTester tester, {String location = '/'}) =>
    pumpRealApp(tester, location: location, size: _desktop, desktop: true);

String _label(WidgetTester tester, int index) =>
    tester.widget<Text>(find.byKey(Key('desktop-tab-label-$index'))).data!;

Finder _tabs() => find.byWidgetPredicate(
  (w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('desktop-tab-label-'),
);

Future<void> _ctrl(WidgetTester tester, LogicalKeyboardKey key, {bool shift = false}) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
  if (shift) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyEvent(key);
  if (shift) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
  await tester.pumpAndSettle();
}

/// Fase 46: the interface of a computer, a sidebar and tabs.
void main() {
  testWidgets('en la PC: barra lateral y pestañas en lugar de las barras del teléfono', (
    tester,
  ) async {
    await _pump(tester);

    expect(find.byKey(const Key('desktop-shell')), findsOneWidget);
    expect(find.byKey(const Key('desktop-sidebar')), findsOneWidget);
    expect(find.byKey(const Key('app-nav-rail')), findsNothing);
    expect(find.byKey(const Key('app-nav-bar')), findsNothing);
    expect(_label(tester, 0), 'Campañas');
  });

  testWidgets('un clic abre en la pestaña de delante; Ctrl + clic, en una nueva', (tester) async {
    await _pump(tester);

    await tester.tap(find.byKey(const Key('desktop-nav-compendium')));
    await tester.pumpAndSettle();
    expect(_tabs(), findsOneWidget);
    expect(_label(tester, 0), 'Compendio');

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.tap(find.byKey(const Key('desktop-nav-dice')));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(_tabs(), findsNWidgets(2));
    expect(_label(tester, 1), 'Dados');
    // Each tab keeps its page: the first is still on the compendium.
    expect(_label(tester, 0), 'Compendio');

    // The middle button opens a new tab too.
    await tester.tap(find.byKey(const Key('desktop-nav-profile')), buttons: kMiddleMouseButton);
    await tester.pumpAndSettle();
    expect(_tabs(), findsNWidgets(3));
    expect(_label(tester, 2), 'Perfil');
  });

  testWidgets('el clic derecho ofrece abrir en una pestaña nueva', (tester) async {
    await _pump(tester);

    await tester.tap(find.byKey(const Key('desktop-nav-dice')), buttons: kSecondaryMouseButton);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('desktop-nav-new-tab')));
    await tester.pumpAndSettle();

    expect(_tabs(), findsNWidgets(2));
    expect(_label(tester, 0), 'Campañas');
    expect(_label(tester, 1), 'Dados');
  });

  testWidgets('Ctrl+T, Ctrl+W, Ctrl+Tab y Ctrl+1 manejan las pestañas', (tester) async {
    await _pump(tester);
    await tester.tap(find.byKey(const Key('desktop-nav-dice')));
    await tester.pumpAndSettle();

    await _ctrl(tester, LogicalKeyboardKey.keyT);
    expect(_tabs(), findsNWidgets(2));
    expect(_label(tester, 1), 'Campañas');

    await _ctrl(tester, LogicalKeyboardKey.digit1);
    await tester.tap(find.byKey(const Key('desktop-nav-compendium')));
    await tester.pumpAndSettle();
    expect(_label(tester, 0), 'Compendio');
    expect(_label(tester, 1), 'Campañas');

    await _ctrl(tester, LogicalKeyboardKey.tab);
    await _ctrl(tester, LogicalKeyboardKey.keyW);
    expect(_tabs(), findsOneWidget);
    expect(_label(tester, 0), 'Compendio');

    // Closing the last tab leaves Campañas.
    await tester.tap(find.byKey(const Key('desktop-tab-close-0')));
    await tester.pumpAndSettle();
    expect(_tabs(), findsOneWidget);
    expect(_label(tester, 0), 'Campañas');
  });

  testWidgets('la barra lateral muestra las secciones de la campaña en uso', (tester) async {
    await _pump(tester, location: '/campaigns/c1/dm');

    expect(tester.widget<Text>(find.byKey(const Key('desktop-campaign-name'))).data, 'La Mina Perdida');
    expect(_label(tester, 0), 'Mesa del DM');
    // Inside the tab, the campaign has no bar of its own.
    expect(find.byKey(const Key('campaign-mode-rail')), findsNothing);
    expect(find.byKey(const Key('campaign-home')), findsNothing);

    await tester.tap(find.byKey(const Key('desktop-nav-members')));
    await tester.pumpAndSettle();
    expect(_label(tester, 0), 'Miembros');

    await tester.tap(find.byKey(const Key('desktop-nav-sessions')));
    await tester.pumpAndSettle();
    expect(_label(tester, 0), 'Sesiones');
  });

  testWidgets('Ctrl+B pliega la barra lateral a sus iconos', (tester) async {
    await _pump(tester);
    expect(tester.getSize(find.byKey(const Key('desktop-sidebar'))).width, 248);

    await _ctrl(tester, LogicalKeyboardKey.keyB);
    expect(tester.getSize(find.byKey(const Key('desktop-sidebar'))).width, 64);

    await tester.tap(find.byKey(const Key('desktop-nav-fold')));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byKey(const Key('desktop-sidebar'))).width, 248);
  });
}

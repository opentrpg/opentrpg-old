import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:opentrpg_core/core/ui/markdown_view.dart';

import '../helpers/app_pump.dart';
import '../support/stress_system/stress_app.dart';
import '../support/stress_system/stress_characters.dart';
import '../support/stress_system/stress_content.dart';
import '../support/stress_system/stress_fixtures.dart';
import '../support/stress_system/visible_texts.dart';

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

Future<void> _section(WidgetTester tester, GoRouter router, String section) async {
  router.go('/campaigns/c1/general');
  await tester.pumpAndSettle();
  await openGeneralSection(tester, section);
}

void main() {
  testWidgets('a player walks lore, maps, journal and library of a system that is not D&D', (
    tester,
  ) async {
    final router = await pumpStressApp(
      tester,
      location: '/campaigns/c1/general',
      fakes: stressFakes(sessions: stressSessions()),
      characters: StressCharactersRepository([stressCharacterJson()]),
      overrides: stressContentOverrides(),
    );
    expectGenericScreen(tester, 'campaign general');

    await _section(tester, router, 'lore');
    expectGenericScreen(tester, 'lore list');
    expect(find.text('Old Maggie'), findsOneWidget);
    expect(find.text('The Boss'), findsNothing);
    await _tap(tester, find.byKey(const Key('lore-l1')));
    expect(locationOf(router), '/campaigns/c1/lore/l1');
    expectGenericScreen(tester, 'lore entry');
    expect(find.byType(MarkdownView), findsWidgets);
    expect(find.textContaining('harbour where the crew hides'), findsOneWidget);

    await _section(tester, router, 'maps');
    expectGenericScreen(tester, 'maps list');
    expect(find.text('Warehouse'), findsOneWidget);
    await _tap(tester, find.byKey(const Key('map-m1')));
    expect(locationOf(router), '/campaigns/c1/maps/m1');
    expectGenericScreen(tester, 'map view');
    expect(find.text('Pier 9'), findsWidgets);
    await _tap(tester, find.byKey(const Key('map-pin-p1')));
    expectGenericScreen(tester, 'pin sheet');
    expect(find.byKey(const Key('pin-sheet')), findsOneWidget);

    await _section(tester, router, 'sessions');
    expectGenericScreen(tester, 'sessions');
    expect(find.textContaining('Aftermath'), findsWidgets);
    await _tap(tester, find.byKey(const Key('session-tile-s2')));
    expect(locationOf(router), '/campaigns/c1/sessions/s2');
    expectGenericScreen(tester, 'session');

    await _section(tester, router, 'journal');
    expectGenericScreen(tester, 'journal');
    expect(find.textContaining('The Heist'), findsOneWidget);
    await _tap(tester, find.byKey(const Key('journal-toggle-s1')));
    expect(find.byKey(const Key('journal-summary-s1')), findsOneWidget);

    await _section(tester, router, 'library');
    expectGenericScreen(tester, 'campaign library');
    expect(find.text('Crew handbook'), findsOneWidget);

    router.go('/');
    await tester.pumpAndSettle();
    await _tap(tester, find.byKey(const Key('nav-library')));
    expectGenericScreen(tester, 'library');
    expect(find.byKey(const Key('library-doc-d1')), findsOneWidget);
  });
}

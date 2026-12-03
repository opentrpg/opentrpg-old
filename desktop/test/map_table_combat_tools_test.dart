import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/test/helpers/party_fakes.dart';
import 'map_table_combat_fixtures.dart';

void main() {
  testWidgets('the tool bar opens and closes the initiative and the characters', (tester) async {
    final party = FakePartyRepository(
      members: [
        makePartyMember(id: 'ch1', name: 'Mirela', ownerUserId: 'p2'),
        makePartyMember(
          id: 'ch2',
          name: 'Berta la posadera',
          ownerUserId: null,
          classIndex: 'rogue',
        ),
      ],
    );
    await pumpCombatTable(tester, encounter: fightRepository(), party: party);
    expect(find.byKey(const Key('encounter-panel')), findsOneWidget);
    expect(find.byKey(const Key('floating-characters')), findsNothing);

    await tester.tap(find.byKey(const Key('tool-rail-characters')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('floating-characters')), findsOneWidget);
    final characters = tester.getRect(find.byKey(const Key('floating-characters')));
    expect(
      characters.top,
      greaterThan(tester.getRect(find.byKey(const Key('island-maps'))).bottom),
    );
    expect(characters.bottom, lessThan(tester.getRect(find.byKey(const Key('island-tools'))).top));

    expect(find.text('Players · 1'), findsOneWidget);
    expect(find.text('NPC · 1'), findsOneWidget);
    expect(find.byKey(const Key('characters-window-fighting-ch1')), findsOneWidget);
    await tester.tap(find.byKey(const Key('characters-window-add-ch2')));
    await tester.pumpAndSettle();
    expect(find.text('Nuevo'), findsWidgets);

    await tester.tap(find.byKey(const Key('tool-rail-initiative')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('encounter-panel')), findsOneWidget);
    await tester.tap(find.byKey(const Key('tool-rail-initiative')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('encounter-panel')), findsNothing);
    await tester.tap(find.byKey(const Key('floating-characters-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('floating-characters')), findsNothing);
    expect(find.byKey(const Key('map-canvas')), findsOneWidget);
  });

  testWidgets('a tool window is dragged and does not leave the map', (tester) async {
    await pumpCombatTable(tester, encounter: fightRepository());
    final before = tester.getRect(find.byKey(const Key('encounter-panel')));
    await tester.drag(find.text('Initiative').first, const Offset(200, 40));
    await tester.pumpAndSettle();
    final after = tester.getRect(find.byKey(const Key('encounter-panel')));
    expect(after.left, before.left + 200);

    await tester.drag(find.text('Initiative').first, const Offset(-5000, -5000));
    await tester.pumpAndSettle();
    final bar = tester.getRect(find.byKey(const Key('encounter-bar')));
    final clamped = tester.getRect(find.byKey(const Key('encounter-panel')));
    expect(clamped.left, 0);
    expect(clamped.top, bar.bottom);
  });

  testWidgets('I, P, D and G open and close the windows; Esc closes the one in front', (
    tester,
  ) async {
    await pumpCombatTable(tester, encounter: fightRepository());
    expect(find.byKey(const Key('encounter-panel')), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.keyP);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('floating-characters')), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyD);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('floating-documents')), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyD);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('floating-documents')), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyG);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('floating-npc')), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('floating-npc')), findsNothing);
    expect(find.byKey(const Key('floating-characters')), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.keyI);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('encounter-panel')), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyI);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('encounter-panel')), findsNothing);
  });

  testWidgets('the tool bar folds into a button', (tester) async {
    await pumpCombatTable(tester, encounter: fightRepository());
    await tester.tap(find.byKey(const Key('tool-rail-fold')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tool-rail')), findsNothing);
    expect(find.byKey(const Key('tool-rail-folded')), findsOneWidget);
    expect(find.byKey(const Key('encounter-panel')), findsOneWidget);
    await tester.tap(find.byKey(const Key('tool-rail-unfold')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tool-rail-initiative')), findsOneWidget);
  });

  testWidgets('the ? of each window explains the tool; the one of the bar, the whole table', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await pumpCombatTable(tester, encounter: fightRepository(), prefs: prefs, desktop: true);
    expect(find.byKey(const Key('tool-rail-help-highlight')), findsOneWidget);
    expect(prefs.getBool('table.helpSeen'), isTrue);

    await tester.tap(find.byKey(const Key('floating-initiative-help')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tool-help-initiative')), findsOneWidget);
    expect(find.textContaining('Roll initiative'), findsWidgets);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('tool-rail-help')));
    await tester.pumpAndSettle();
    expect(find.text('Herramientas de la mesa'), findsOneWidget);
    expect(find.text('Open or close Quick NPC'), findsOneWidget);
    expect(find.byKey(const Key('table-shortcut-reveal')), findsOneWidget);
    await tester.tap(find.text('Cerrar'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tool-rail-help-highlight')), findsNothing);
  });
}

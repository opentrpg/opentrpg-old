import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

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

Future<void> _place(WidgetTester tester, String place) async {
  await _tap(tester, find.byKey(Key('desktop-nav-$place')));
  expectGenericScreen(tester, 'DM $place');
}

void main() {
  testWidgets('the DM uses the desktop map table of a system that is not D&D', (tester) async {
    await pumpStressApp(
      tester,
      location: '/campaigns/c1/maps/m1',
      fakes: stressFakes(role: CampaignRole.owner, sessions: stressSessions()),
      characters: StressCharactersRepository([stressCharacterJson()]),
      overrides: stressContentOverrides(isDm: true),
      desktop: true,
      size: const Size(1400, 900),
    );
    expect(find.byKey(const Key('map-workbench')), findsOneWidget);
    expectGenericScreen(tester, 'map table');
    expect(find.text('Pier 9'), findsWidgets);
    await _tap(tester, find.byKey(const Key('map-pin-p1')));
    expectGenericScreen(tester, 'map table pin');

    await _place(tester, 'table');
    await _place(tester, 'maps');
    expect(find.text('Warehouse'), findsWidgets);
    await _place(tester, 'lore');
    expect(find.text('The Boss'), findsWidgets);
    await _tap(tester, find.byKey(const Key('lore-l1')));
    expectGenericScreen(tester, 'DM lore entry');
    expect(find.textContaining('harbour where the crew hides'), findsOneWidget);
    await _place(tester, 'journal');
    await _tap(tester, find.byKey(const Key('journal-toggle-s1')));
    expect(find.byKey(const Key('journal-edit-s1')), findsOneWidget);
    await _place(tester, 'library');
    expect(find.text('Crew handbook'), findsWidgets);
    await _tap(tester, find.text('Library'));
    expectGenericScreen(tester, 'DM library');
    await _place(tester, 'dice');
    await _place(tester, 'compendium');
  });
}

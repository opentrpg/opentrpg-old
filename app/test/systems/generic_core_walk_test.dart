import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/characters/data/characters_controller.dart';
import 'package:opentrpg_core/features/dice/data/dice_controller.dart';

import '../helpers/app_pump.dart';
import '../helpers/dice_helpers.dart';
import '../support/stress_system/stress_app.dart';
import '../support/stress_system/stress_characters.dart';
import '../support/stress_system/stress_fixtures.dart';
import '../support/stress_system/visible_texts.dart';

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a player walks the app of a system that is not D&D', (tester) async {
    final router = await pumpStressApp(
      tester,
      location: '/',
      fakes: stressFakes(),
      characters: StressCharactersRepository([stressCharacterJson()]),
      overrides: [
        diceRandomProvider.overrideWithValue(SequenceRandom([6, 2, 5])),
      ],
    );
    expectGenericScreen(tester, 'campaigns list');

    await _tap(tester, find.text('Night Shift'));
    expect(locationOf(router), '/campaigns/c1/player');
    expectGenericScreen(tester, 'campaign');
    expect(find.byKey(const Key('stress-track')), findsOneWidget);
    await _tap(tester, find.byKey(const Key('player-subview-detail')));
    expectGenericScreen(tester, 'player session');
    expect(find.byKey(const Key('player-shops')), findsNothing);
    await _tap(tester, find.byKey(const Key('nav-general')));
    expectGenericScreen(tester, 'campaign general');
    expect(find.text('Game system: Stress'), findsOneWidget);

    await _tap(tester, find.byKey(const Key('nav-characters')));
    expectGenericScreen(tester, 'characters');
    expect(find.text('Stress 1'), findsOneWidget);
    await _tap(tester, find.byKey(const Key('character-ch1')));
    expect(locationOf(router), '/characters/ch1');
    expectGenericScreen(tester, 'combat view');
    expect(find.text('Stress 1 / 6'), findsOneWidget);

    await _tap(tester, find.byKey(const Key('dice-fab')));
    await tester.enterText(find.byKey(const Key('dice-expression')), '3d6');
    await _tap(tester, find.byKey(const Key('dice-roll')));
    expectGenericScreen(tester, 'dice sheet');
    expect(find.byKey(const Key('die-d20')), findsNothing);
    expect(find.byKey(const Key('die-d6')), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('dice-result-total'))).data, '13');
    expect(find.text('Successes: 2'), findsOneWidget);
    expect(find.text('[6 2 5] · Successes: 2'), findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    await openDetailTab(tester, 'tab-track');
    expectGenericScreen(tester, 'detail tab');
    await openDetailTab(tester, 'tab-inventory');
    expectGenericScreen(tester, 'inventory');
    expect(find.text('Rope'), findsOneWidget);
    expect(find.text('Gear'), findsWidgets);
    await openDetailTab(tester, 'tab-notes');
    expectGenericScreen(tester, 'notes');
    expect(find.byKey(const Key('sheet-personality')), findsNothing);
    expect(find.byKey(const Key('sheet-personality-empty')), findsNothing);

    router.go('/');
    await tester.pumpAndSettle();
    await _tap(tester, find.byKey(const Key('nav-dice')));
    expectGenericScreen(tester, 'dice page');
    expect(find.text('3d6'), findsWidgets);
    await _tap(tester, find.byKey(const Key('nav-compendium')));
    expectGenericScreen(tester, 'compendium');
    await _tap(tester, find.byKey(const Key('nav-profile')));
    expectGenericScreen(tester, 'profile');
    await _tap(tester, find.byKey(const Key('home-appearance')));
    expectGenericScreen(tester, 'appearance');
    expect(find.byKey(const Key('stress-sample')), findsOneWidget);
  });

  testWidgets('the DM walks the campaign and sees stress changes in the feed', (tester) async {
    final characters = StressCharactersRepository([stressCharacterJson()]);
    await pumpStressApp(
      tester,
      location: '/campaigns/c1',
      fakes: stressFakes(role: CampaignRole.owner),
      characters: characters,
      desktop: true,
      size: const Size(1400, 900),
    );
    expectGenericScreen(tester, 'campaign');
    for (final place in ['role', 'sessions', 'members', 'content', 'settings', 'characters']) {
      await _tap(tester, find.byKey(Key('desktop-nav-$place')));
      expectGenericScreen(tester, 'DM $place');
      if (place == 'role') expect(find.byKey(const Key('dm-shops')), findsNothing);
    }
    expect(find.byKey(const Key('desktop-nav-shops')), findsNothing);
    await _tap(tester, find.byKey(const Key('character-ch1')));
    expectGenericScreen(tester, 'DM character');
    expect(find.byKey(const Key('stress-track')), findsOneWidget);

    characters.setStress('ch1', 2);
    ProviderScope.containerOf(tester.element(find.byKey(const Key('desktop-shell'))))
        .invalidate(campaignCharactersControllerProvider('c1'));
    await tester.pumpAndSettle();
    expectGenericScreen(tester, 'DM feed');
    expect(find.text('stress 1 → 2 / 6'), findsOneWidget);
  });
}

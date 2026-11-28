import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_dnd5e/encounter/encounter_repository.dart';

import '../../app/test/helpers/app_pump.dart';
import '../../app/test/helpers/catalog_fakes.dart';
import '../../app/test/helpers/encounter_fakes.dart';
import '../../app/test/helpers/fakes.dart';
import '../../app/test/helpers/party_fakes.dart';

/// "Ver hoja completa" opens the full sheet of the character (in a new tab on
/// the computer), never a summary of it.
void main() {
  AppFakes fakes() => AppFakes(
    campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: CampaignRole.owner)]),
    party: FakePartyRepository(members: [makePartyMember(name: 'Urk')]),
    catalog: FakeCatalogRepository(),
  );

  Iterable<String> tabs(WidgetTester tester) => [
    for (final e
        in find
            .byWidgetPredicate(
              (w) =>
                  w.key is ValueKey<String> &&
                  (w.key! as ValueKey<String>).value.startsWith('desktop-tab-label-'),
            )
            .evaluate())
      (e.widget as Text).data!,
  ];

  testWidgets('en la Mesa del DM, "Ver hoja completa" abre la hoja en otra pestaña', (
    tester,
  ) async {
    await pumpRealApp(tester, location: '/campaigns/c1/dm', fakes: fakes(), desktop: true);
    final before = tabs(tester).length;

    await tester.tap(find.byKey(const Key('party-member-ch1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('dm-character-sheet')), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('dm-open-sheet')));
    await tester.tap(find.byKey(const Key('dm-open-sheet')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('dm-character-sheet')), findsNothing);
    expect(tabs(tester).length, before + 1);
  });

  testWidgets('en la Mesa, "Ver hoja completa" del combatiente abre la hoja, no el resumen', (
    tester,
  ) async {
    final fight = FakeEncounterRepository(
      activeId: 'urk',
      combatants: [
        makeCharacterCombatant(id: 'urk', name: 'Urk', characterId: 'ch1', initiative: 12),
      ],
    );
    await pumpRealApp(
      tester,
      location: '/campaigns/c1/encounter',
      fakes: fakes(),
      desktop: true,
      size: const Size(1600, 900),
      overrides: [encounterRepositoryProvider.overrideWithValue(fight)],
    );
    final before = tabs(tester).length;
    await tester.tap(find.byKey(const Key('combatant-row-urk')));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('sheet-open-character-urk')));
    await tester.tap(find.byKey(const Key('sheet-open-character-urk')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('dm-character-sheet')), findsNothing);
    expect(tabs(tester).length, before + 1);
  });
}

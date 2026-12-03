import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/catalog/catalog_models.dart';
import 'package:opentrpg_dnd5e/catalog/data/beast_models.dart';
import 'package:opentrpg_dnd5e/i18n/glossary.dart';

import 'encounter_fixtures.dart';
import 'helpers/app_pump.dart';
import 'helpers/catalog_fakes.dart';
import 'helpers/encounter_fakes.dart';

const _skeleton = Beast(
  index: 'skeleton',
  name: 'Skeleton',
  challengeRating: 0.25,
  challengeRatingText: '1/4',
  armorClass: 13,
  hitPoints: 13,
  type: 'undead',
  source: 'srd',
);

const _wolf = Beast(index: 'wolf', name: 'Wolf', source: 'srd');

FakeEncounterRepository _encounter() => FakeEncounterRepository(
  combatants: [
    makeCreatureCombatant(id: 's1', name: 'Skeleton', index: 'skeleton', initiative: 15),
    makeCreatureCombatant(id: 's2', name: 'Bonesy', index: 'skeleton', initiative: 10),
  ],
);

void main() {
  tearDown(() => debugGlossaryLanguageOverride = null);

  testWidgets('in Spanish "esqueleto" finds the SRD Skeleton without a pack name', (tester) async {
    debugGlossaryLanguageOverride = 'es';
    final catalog = FakeCatalogRepository(
      beastList: const [_skeleton, _wolf],
      sourceList: const [CatalogSource(id: 'srd', name: 'SRD 5.1')],
    );
    await pumpEncounter(tester, fakes: AppFakes(catalog: catalog));

    await tester.tap(find.byKey(const Key('encounter-add')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('encounter-add-creature')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('creature-search')), 'esqueleto');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    final option = find.byKey(const Key('creature-option-skeleton'));
    expect(option, findsOneWidget);
    expect(find.descendant(of: option, matching: find.text('Esqueleto')), findsOneWidget);
    expect(find.byKey(const Key('creature-option-wolf')), findsNothing);
  });

  testWidgets('in Spanish the encounter list names SRD creatures in Spanish', (tester) async {
    debugGlossaryLanguageOverride = 'es';
    await pumpEncounter(tester, encounter: _encounter());

    expect(find.text('Esqueleto'), findsWidgets);
    expect(find.text('Skeleton'), findsNothing);
    expect(find.text('Bonesy'), findsWidgets);
  });

  testWidgets('in English the encounter list keeps the SRD name', (tester) async {
    await pumpEncounter(tester, encounter: _encounter());

    expect(find.text('Skeleton'), findsWidgets);
    expect(find.text('Esqueleto'), findsNothing);
  });
}

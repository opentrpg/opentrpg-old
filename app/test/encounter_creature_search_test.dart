import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/catalog/catalog_models.dart';
import 'package:opentrpg_dnd5e/catalog/data/beast_models.dart';

import 'encounter_fixtures.dart';
import 'helpers/app_pump.dart';
import 'helpers/catalog_fakes.dart';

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

const _packSkeleton = Beast(
  index: 'realms-skeleton',
  name: 'Skeleton',
  challengeRating: 0.25,
  challengeRatingText: '1/4',
  armorClass: 12,
  hitPoints: 15,
  type: 'undead',
  source: 'realms',
);

const _wolf = Beast(
  index: 'wolf',
  name: 'Wolf',
  challengeRating: 0.25,
  challengeRatingText: '1/4',
  armorClass: 13,
  hitPoints: 11,
  source: 'srd',
);

void main() {
  testWidgets('a Spanish name finds the creature and each result names its pack', (tester) async {
    final catalog = FakeCatalogRepository(
      beastList: const [_skeleton, _packSkeleton, _wolf],
      sourceList: const [
        CatalogSource(id: 'srd', name: 'SRD 5.1'),
        CatalogSource(id: 'realms', name: 'Example Realms'),
      ],
    );
    catalog.beastAliases.addAll({
      'skeleton': ['Esqueleto'],
      'realms-skeleton': ['Esqueleto'],
    });
    await pumpEncounter(tester, fakes: AppFakes(catalog: catalog));

    await tester.tap(find.byKey(const Key('encounter-add')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('encounter-add-creature')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('creature-search')), 'ésqueleto');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('creature-option-skeleton')), findsOneWidget);
    expect(find.byKey(const Key('creature-option-realms-skeleton')), findsOneWidget);
    expect(find.byKey(const Key('creature-option-wolf')), findsNothing);
    expect(find.text('SRD · undead · CR 1/4 · AC 13 · 13 HP'), findsOneWidget);
    expect(find.text('Example Realms · undead · CR 1/4 · AC 12 · 15 HP'), findsOneWidget);
  });
}

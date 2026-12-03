import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/dice/data/dice_controller.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';

import 'dice_test.dart' show SequenceRandom;
import 'helpers/app_pump.dart';
import 'helpers/catalog_fakes.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';

const folkTable = HeightWeightTable(
  baseHeightInches: 50,
  heightModifier: '2d8',
  baseWeightPounds: 100,
  weightModifier: '2d4',
);

const tallTable = HeightWeightTable(
  baseHeightInches: 60,
  heightModifier: '2d6',
  baseWeightPounds: 120,
  weightModifier: '1',
);

FakeCatalogRepository heightWeightCatalog() => FakeCatalogRepository(
  classList: [ClassSummary(index: 'fighter', name: 'Fighter', hitDie: 10)],
  raceList: const [
    RaceSummary(index: 'folk', name: 'Folk', speed: 30, subraceIndexes: ['tall-folk']),
    RaceSummary(index: 'human', name: 'Human', speed: 30),
  ],
  raceDetails: {
    'folk': const RaceDetail(
      index: 'folk',
      name: 'Folk',
      speed: 30,
      heightWeight: folkTable,
      subraces: [
        Subrace(index: 'short-folk', name: 'Short Folk'),
        Subrace(index: 'tall-folk', name: 'Tall Folk', heightWeight: tallTable),
      ],
    ),
    'human': const RaceDetail(index: 'human', name: 'Human', speed: 30),
  },
);

const wizardArgs = (campaignId: 'c1', ownerUserId: null);

Future<void> tapHeightWeight(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<FakeCharactersRepository> pumpHeightWeight(
  WidgetTester tester, {
  required String location,
  List<Map<String, dynamic>> characters = const [],
  int face = 4,
}) async {
  final repository = FakeCharactersRepository(characters: characters);
  await pumpRealApp(
    tester,
    location: location,
    fakes: AppFakes(
      campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: CampaignRole.player)]),
      characters: repository,
      catalog: heightWeightCatalog(),
    ),
    overrides: [diceRandomProvider.overrideWithValue(SequenceRandom.always(face))],
  );
  return repository;
}

String fieldText(WidgetTester tester, String key) => tester
    .widget<TextField>(find.descendant(of: find.byKey(Key(key)), matching: find.byType(TextField)))
    .controller!
    .text;

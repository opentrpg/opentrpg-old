import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/ui/selection_grid.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';
import 'package:opentrpg_dnd5e/characters/data/character_wizard_controller.dart';

import 'dice_test.dart' show SequenceRandom;
import 'helpers/app_pump.dart';
import 'helpers/catalog_fakes.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';
import 'helpers/item_fakes.dart';
import 'helpers/wizard_score_helpers.dart';

const cartographerJsonPersonalityRollTables = <String, dynamic>{
  'index': 'pack-cartografo',
  'name': 'Cartógrafo de ejemplo',
  'featureName': '',
  'featureDescription': [],
  'skillProficiencies': [],
  'startingEquipmentText': '',
  'startingEquipment': null,
  'source': 'pack',
  'choices': null,
  'toolProficiencies': [],
  'personality': {
    'traits': [
      {'text': 'Rasgo ficticio A.', 'tags': {}},
      {'text': 'Rasgo ficticio B.', 'tags': {}},
      {'text': 'Rasgo ficticio C.', 'tags': {}},
    ],
    'ideals': [
      {
        'text': 'Ideal ficticio uno.',
        'tags': {'alignment': 'Lawful'},
      },
      {
        'text': 'Ideal ficticio dos.',
        'tags': {'alignment': 'Any'},
      },
    ],
    'bonds': [
      {'text': 'Vínculo ficticio uno.', 'tags': {}},
      {'text': 'Vínculo ficticio dos.', 'tags': {}},
    ],
    'flaws': [
      {'text': 'Defecto ficticio uno.', 'tags': {}},
      {'text': 'Defecto ficticio dos.', 'tags': {}},
    ],
  },
  'optionalTables': [
    {
      'key': 'specialty',
      'name': 'Especialidad',
      'entries': [
        {'text': 'Costas', 'tags': {}},
        {
          'text': 'Cuevas',
          'tags': {'zona': 'Subsuelo'},
        },
      ],
    },
  ],
};

final cartographerPersonalityRollTables = Background.fromJson(
  cartographerJsonPersonalityRollTables,
);
final traitsPersonalityRollTables = [
  for (final e in cartographerPersonalityRollTables.personality!.traits) e.text,
];
final idealsPersonalityRollTables = cartographerPersonalityRollTables.personality!.ideals;
final bondsPersonalityRollTables = [
  for (final e in cartographerPersonalityRollTables.personality!.bonds) e.text,
];
final flawsPersonalityRollTables = [
  for (final e in cartographerPersonalityRollTables.personality!.flaws) e.text,
];

FakeCatalogRepository catalogPersonalityRollTables() => FakeCatalogRepository(
  classList: const [ClassSummary(index: 'fighter', name: 'Fighter', hitDie: 10)],
  classDetails: {
    'fighter': const ClassDetail(
      index: 'fighter',
      name: 'Fighter',
      hitDie: 10,
      savingThrows: ['str', 'con'],
      skillChoices: SkillChoices(choose: 2, from: ['athletics', 'perception', 'survival']),
      levels: [ClassLevel(level: 1)],
    ),
  },
  raceList: const [RaceSummary(index: 'dwarf', name: 'Dwarf', speed: 25)],
  raceDetails: {
    'dwarf': const RaceDetail(
      index: 'dwarf',
      name: 'Dwarf',
      speed: 25,
      languages: ['Common', 'Dwarvish'],
    ),
  },
  backgroundList: [
    cartographerPersonalityRollTables,
    const Background(index: 'pack-vacio', name: 'Trasfondo sin tablas'),
    Background.fromJson({
      ...cartographerJsonPersonalityRollTables,
      'index': 'acolyte',
      'name': 'Acolyte',
      'source': 'srd',
    }),
  ],
);

Future<void> tapPersonalityRollTables(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> tapKeyPersonalityRollTables(WidgetTester tester, String key) =>
    tapPersonalityRollTables(tester, find.byKey(Key(key)));

Future<void> nextPersonalityRollTables(WidgetTester tester) =>
    tapKeyPersonalityRollTables(tester, 'wizard-next');

Future<FakeCharactersRepository> toBackgroundPersonalityRollTables(
  WidgetTester tester,
  String background,
) async {
  final characters = FakeCharactersRepository();
  await pumpRealApp(
    tester,
    location: '/campaigns/c1/characters/new',
    fakes: AppFakes(
      campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: CampaignRole.player)]),
      characters: characters,
      inventory: FakeInventoryRepository(),
      catalog: catalogPersonalityRollTables(),
    ),
    overrides: [wizardRandomProvider.overrideWithValue(SequenceRandom.always(1))],
  );
  await tester.enterText(find.byKey(const Key('wizard-name')), 'Merlina');
  await tester.pumpAndSettle();
  await nextPersonalityRollTables(tester);
  await tapKeyPersonalityRollTables(tester, 'race-dwarf');
  await nextPersonalityRollTables(tester);
  await tapKeyPersonalityRollTables(tester, 'class-fighter');
  await nextPersonalityRollTables(tester);
  await typeWizardScores(tester);
  await nextPersonalityRollTables(tester);
  await tapKeyPersonalityRollTables(tester, 'wizard-background');
  await tapPersonalityRollTables(tester, find.text(background).last);
  return characters;
}

Future<FakeCharactersRepository> toPersonalityPersonalityRollTables(
  WidgetTester tester,
  String background,
) async {
  final characters = await toBackgroundPersonalityRollTables(tester, background);
  await tapKeyPersonalityRollTables(tester, 'skill-athletics');
  await tapKeyPersonalityRollTables(tester, 'skill-survival');
  await nextPersonalityRollTables(tester);
  expect(find.byKey(const Key('step-personality')), findsOneWidget);
  return characters;
}

Future<void> submitPersonalityRollTables(WidgetTester tester) async {
  while (find.byKey(const Key('wizard-submit')).evaluate().isEmpty) {
    await nextPersonalityRollTables(tester);
  }
  await tapKeyPersonalityRollTables(tester, 'wizard-submit');
}

SelectionState tilePersonalityRollTables(WidgetTester tester, String key) =>
    tester.widget<SelectionTile>(find.byKey(Key(key))).state;

String fieldPersonalityRollTables(WidgetTester tester, String key) =>
    tester.widget<TextField>(find.byKey(Key(key))).controller!.text;

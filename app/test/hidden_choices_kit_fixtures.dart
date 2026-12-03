import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';

import 'helpers/app_pump.dart';
import 'helpers/catalog_fakes.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';
import 'helpers/wizard_score_helpers.dart';
import 'hidden_choices_fixtures.dart';

const toolsCategory = EquipmentCategory(
  index: 'artisans-tools',
  name: "Artisan's Tools",
  items: [
    EquipmentCategoryItem(templateId: 't-brewer', index: 'brewers-supplies', name: "Brewer's"),
    EquipmentCategoryItem(templateId: 't-smith', index: 'smiths-tools', name: "Smith's"),
  ],
);

const kitPick = StartingCategoryPick(
  category: 'artisans-tools',
  name: "Artisan's tools",
  proficientOnly: true,
);

const kitEquipment = StartingEquipment(
  choices: [
    StartingEquipmentChoice(
      description: 'Un kit de artesano',
      options: [
        StartingEquipmentOption(label: 'Un kit de artesano', categories: [kitPick]),
      ],
    ),
  ],
);

ClassDetail hiddenFighter({List<String> tools = const []}) => ClassDetail(
  index: 'fighter',
  name: 'Fighter',
  hitDie: 10,
  savingThrows: const ['str', 'con'],
  skillChoices: const SkillChoices(choose: 1, from: ['athletics', 'perception']),
  startingEquipment: kitEquipment,
  levels: const [ClassLevel(level: 1)],
  toolProficiencies: tools,
);

FakeCatalogRepository hiddenCatalog({List<String> tools = const []}) => FakeCatalogRepository(
  classList: const [
    ClassSummary(index: 'fighter', name: 'Fighter', hitDie: 10),
    ClassSummary(index: 'rogue', name: 'Rogue', hitDie: 8),
  ],
  classDetails: {
    'fighter': hiddenFighter(tools: tools),
    'rogue': rogueClass,
  },
  raceList: const [RaceSummary(index: 'human', name: 'Human', speed: 30)],
  raceDetails: {
    'human': const RaceDetail(index: 'human', name: 'Human', speed: 30, languages: ['Common']),
  },
  backgroundList: const [Background(index: 'acolyte', name: 'Acolyte')],
  equipmentCategories: const {'artisans-tools': toolsCategory},
);

Future<void> hiddenTap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> hiddenNext(WidgetTester tester) async {
  await hiddenTap(tester, find.byKey(const Key('wizard-next')));
  if (find.byKey(const Key('step-personality')).evaluate().isNotEmpty) {
    await hiddenTap(tester, find.byKey(const Key('wizard-next')));
  }
}

Future<void> hiddenToEquipment(WidgetTester tester, {List<String> tools = const []}) async {
  await pumpRealApp(
    tester,
    location: '/campaigns/c1/characters/new',
    fakes: AppFakes(
      campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: CampaignRole.player)]),
      characters: FakeCharactersRepository(),
      catalog: hiddenCatalog(tools: tools),
    ),
  );
  await tester.enterText(find.byKey(const Key('wizard-name')), 'Brunhild');
  await tester.pumpAndSettle();
  await hiddenNext(tester);
  await hiddenTap(tester, find.byKey(const Key('race-human')));
  await hiddenNext(tester);
  await hiddenTap(tester, find.byKey(const Key('class-fighter')));
  await hiddenNext(tester);
  await typeWizardScores(tester);
  await hiddenNext(tester);
  await hiddenTap(tester, find.byKey(const Key('wizard-background')));
  await hiddenTap(tester, find.text('Acolyte').last);
  await hiddenTap(tester, find.byKey(const Key('skill-athletics')));
  await hiddenNext(tester);
  expect(find.byKey(const Key('step-equipment')), findsOneWidget);
}

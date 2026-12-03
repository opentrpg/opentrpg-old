import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';

import 'helpers/app_pump.dart';
import 'helpers/catalog_fakes.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';
import 'helpers/wizard_score_helpers.dart';

const fighterWithChoices = ClassDetail(
  index: 'fighter',
  name: 'Fighter',
  hitDie: 10,
  savingThrows: ['str', 'con'],
  skillChoices: SkillChoices(choose: 2, from: ['athletics', 'perception', 'survival']),
  levels: [ClassLevel(level: 1)],
  hasLevelOneChoices: true,
);

FakeCatalogRepository firstClassCatalog({bool classAsks = true}) => FakeCatalogRepository(
  classList: const [ClassSummary(index: 'fighter', name: 'Fighter', hitDie: 10)],
  classDetails: {
    'fighter': classAsks
        ? fighterWithChoices
        : const ClassDetail(
            index: 'fighter',
            name: 'Fighter',
            hitDie: 10,
            savingThrows: ['str', 'con'],
            skillChoices: SkillChoices(choose: 2, from: ['athletics', 'perception', 'survival']),
            levels: [ClassLevel(level: 1)],
          ),
  },
  raceList: const [
    RaceSummary(index: 'human', name: 'Human', speed: 30),
    RaceSummary(index: 'half-elf', name: 'Half-Elf', speed: 30),
  ],
  raceDetails: {
    'human': const RaceDetail(index: 'human', name: 'Human', speed: 30, languages: ['Common']),
    'half-elf': const RaceDetail(
      index: 'half-elf',
      name: 'Half-Elf',
      speed: 30,
      languages: ['Common', 'Elvish'],
      choices: OriginChoiceSpec(kinds: {'skills'}),
    ),
  },
  backgroundList: const [Background(index: 'acolyte', name: 'Acolyte')],
);

List<Map<String, dynamic>> firstClassChoicesJson() => [
  makeOriginChoiceJson(
    key: 'class.fighting-style',
    name: 'Fighting Style',
    kind: 'OptionSet',
    source: 'class',
    classIndex: 'fighter',
    level: 1,
    setId: 'fighting-styles',
    note: 'Un estilo de combate.',
    options: [
      {
        'index': 'estilo-defensa',
        'name': 'Estilo de ejemplo defensivo',
        'eligible': true,
        'description': ['+1 a la CA con armadura.'],
      },
      {
        'index': 'estilo-arma',
        'name': 'Estilo de ejemplo con arma',
        'eligible': true,
        'description': ['Elige un arma.'],
      },
    ],
  ),
  makeOriginChoiceJson(
    key: 'class.estilo-arma-weapon',
    name: 'Arma del estilo',
    kind: 'Weapon',
    source: 'class',
    classIndex: 'fighter',
    level: 1,
    requires: {'choiceKey': 'class.fighting-style', 'index': 'estilo-arma'},
    options: [
      {'index': 'longsword', 'name': 'Longsword', 'eligible': true, 'description': <String>[]},
    ],
  ),
  makeOriginChoiceJson(
    key: 'class.gaming-set',
    name: 'Juego de ejemplo',
    kind: 'Tool',
    source: 'class',
    classIndex: 'fighter',
    level: 1,
    freeText: true,
    options: const [],
  ),
];

Future<void> firstClassTap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> firstClassNext(WidgetTester tester) async {
  await firstClassTap(tester, find.byKey(const Key('wizard-next')));
  if (find.byKey(const Key('step-personality')).evaluate().isNotEmpty) {
    await firstClassTap(tester, find.byKey(const Key('wizard-next')));
  }
}

Future<FakeCharactersRepository> firstClassToBackground(
  WidgetTester tester, {
  required List<Map<String, dynamic>> choices,
  String race = 'human',
  bool classAsks = true,
}) async {
  final characters = FakeCharactersRepository()..originPlan = makeOriginChoicesJson(choices);
  await pumpRealApp(
    tester,
    location: '/campaigns/c1/characters/new',
    fakes: AppFakes(
      campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: CampaignRole.player)]),
      characters: characters,
      catalog: firstClassCatalog(classAsks: classAsks),
    ),
  );
  await tester.enterText(find.byKey(const Key('wizard-name')), 'Brunhild');
  await tester.pumpAndSettle();
  await firstClassNext(tester);
  await firstClassTap(tester, find.byKey(Key('race-$race')));
  await firstClassNext(tester);
  await firstClassTap(tester, find.byKey(const Key('class-fighter')));
  await firstClassNext(tester);
  await typeWizardScores(tester);
  await firstClassNext(tester);
  await firstClassTap(tester, find.byKey(const Key('wizard-background')));
  await firstClassTap(tester, find.text('Acolyte').last);
  await firstClassTap(tester, find.byKey(const Key('skill-athletics')));
  await firstClassTap(tester, find.byKey(const Key('skill-survival')));
  return characters;
}

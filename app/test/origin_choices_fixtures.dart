import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';
import 'package:opentrpg_dnd5e/session/campaign_rules.dart';

import 'helpers/app_pump.dart';
import 'helpers/catalog_fakes.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';
import 'helpers/wizard_score_helpers.dart';

FakeCatalogRepository originCatalog() => FakeCatalogRepository(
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
  raceList: const [
    RaceSummary(index: 'half-elf', name: 'Half-Elf', speed: 30),
    RaceSummary(index: 'human', name: 'Human', speed: 30),
  ],
  raceDetails: {
    'half-elf': const RaceDetail(
      index: 'half-elf',
      name: 'Half-Elf',
      speed: 30,
      languages: ['Common', 'Elvish'],
      choices: OriginChoiceSpec(kinds: {'abilityBonuses', 'skills', 'languages'}),
    ),
    'human': const RaceDetail(index: 'human', name: 'Human', speed: 30, languages: ['Common']),
  },
  backgroundList: const [
    Background(
      index: 'acolyte',
      name: 'Acolyte',
      choices: OriginChoiceSpec(kinds: {'languages'}),
    ),
  ],
  itemDetails: const {
    'longsword': ItemDetail(id: 'longsword', name: 'Longsword', category: 'Weapon', costCp: 1500),
  },
);

List<Map<String, dynamic>> halfElfChoicesJson({bool withLanguages = true}) => [
  makeOriginChoiceJson(
    key: 'race.abilityBonuses',
    name: 'Mejora de característica (raza)',
    kind: 'AbilityBonus',
    choose: 2,
    amount: 1,
    note: '+1 a 2 características distintas.',
    options: [
      for (final a in const [('str', 'Fuerza'), ('dex', 'Destreza'), ('wis', 'Sabiduría')])
        {'index': a.$1, 'name': a.$2, 'eligible': true, 'description': <String>[]},
    ],
  ),
  makeOriginChoiceJson(),
  if (withLanguages)
    makeOriginChoiceJson(
      key: 'race.languages',
      name: 'Idiomas (raza)',
      kind: 'Language',
      required: 0,
      note: 'Opcional: el asistente de creación ya pide los idiomas en su propio paso.',
      options: [
        {'index': 'Dwarvish', 'name': 'Dwarvish', 'eligible': true, 'description': <String>[]},
      ],
    ),
];

Future<void> originTap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> originNext(WidgetTester tester) async {
  await originTap(tester, find.byKey(const Key('wizard-next')));
  if (find.byKey(const Key('step-personality')).evaluate().isNotEmpty) {
    await originTap(tester, find.byKey(const Key('wizard-next')));
  }
}

const originArgs = (campaignId: 'c1', ownerUserId: null);

Future<FakeCharactersRepository> originToBackground(
  WidgetTester tester, {
  List<Map<String, dynamic>>? choices,
  String race = 'half-elf',
  bool pushed = false,
  CampaignRules? rules,
}) async {
  final characters = FakeCharactersRepository()
    ..originPlan = makeOriginChoicesJson(choices ?? halfElfChoicesJson());
  if (rules != null) characters.campaignRulesById['c1'] = rules;
  final router = await pumpRealApp(
    tester,
    location: pushed ? '/campaigns/c1' : '/campaigns/c1/characters/new',
    fakes: AppFakes(
      campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: CampaignRole.player)]),
      characters: characters,
      catalog: originCatalog(),
    ),
  );
  if (pushed) {
    router.push('/campaigns/c1/characters/new');
    await tester.pumpAndSettle();
  }
  await tester.enterText(find.byKey(const Key('wizard-name')), 'Merlina');
  await tester.pumpAndSettle();
  await originNext(tester);
  await originTap(tester, find.byKey(Key('race-$race')));
  await originNext(tester);
  await originTap(tester, find.byKey(const Key('class-fighter')));
  await originNext(tester);
  await typeWizardScores(tester);
  await originNext(tester);
  await originTap(tester, find.byKey(const Key('wizard-background')));
  await originTap(tester, find.text('Acolyte').last);
  await originTap(tester, find.byKey(const Key('skill-athletics')));
  await originTap(tester, find.byKey(const Key('skill-survival')));
  return characters;
}

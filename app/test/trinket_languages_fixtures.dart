import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/ui/selection_grid.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';

import 'helpers/app_pump.dart';
import 'helpers/catalog_fakes.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';
import 'helpers/item_fakes.dart';
import 'helpers/wizard_score_helpers.dart';
import 'grant_group_fixtures.dart';

FakeCatalogRepository trinketCatalog({List<Trinket> trinkets = const []}) => FakeCatalogRepository(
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
    RaceSummary(index: 'dwarf', name: 'Dwarf', speed: 25),
    RaceSummary(index: 'elf', name: 'Elf', speed: 30, subraceIndexes: ['high-elf']),
    RaceSummary(index: 'human', name: 'Human', speed: 30),
  ],
  raceDetails: {
    'dwarf': const RaceDetail(
      index: 'dwarf',
      name: 'Dwarf',
      speed: 25,
      languages: ['Common', 'Dwarvish'],
    ),
    'elf': RaceDetail(
      index: 'elf',
      name: 'Elf',
      speed: 30,
      languages: ['Common', 'Elvish'],
      subraces: [
        Subrace(
          index: 'high-elf',
          name: 'High Elf',
          choices: OriginChoiceSpec.fromJson(
            choicesJson(languages: [groupJson('extra-language', choose: 1)]),
          ),
        ),
      ],
    ),
    'human': RaceDetail(
      index: 'human',
      name: 'Human',
      speed: 30,
      languages: ['Common'],
      choices: OriginChoiceSpec.fromJson(choicesJson(languages: [groupJson('base', choose: 1)])),
    ),
  },
  backgroundList: [
    Background(
      index: 'acolyte',
      name: 'Acolyte',
      choices: OriginChoiceSpec.fromJson(acolyteChoicesJson),
    ),
    Background(
      index: 'guardia-ejemplo',
      name: 'Guardia de ejemplo',
      choices: OriginChoiceSpec.fromJson(
        choicesJson(
          languages: [
            groupJson('base', choose: 1, from: ['Giant', 'Orc']),
          ],
        ),
      ),
    ),
  ],
  trinketList: trinkets,
);

class TrinketSetup {
  TrinketSetup(this.characters, this.inventory);

  final FakeCharactersRepository characters;
  final FakeInventoryRepository inventory;
}

Future<void> trinketTap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> trinketNext(WidgetTester tester) async {
  await trinketTap(tester, find.byKey(const Key('wizard-next')));
  if (find.byKey(const Key('step-personality')).evaluate().isNotEmpty) {
    await trinketTap(tester, find.byKey(const Key('wizard-next')));
  }
}

Future<TrinketSetup> trinketToBackground(
  WidgetTester tester, {
  required String race,
  String? subrace,
  String? background,
  List<Trinket> trinkets = const [],
}) async {
  final characters = FakeCharactersRepository();
  final inventory = FakeInventoryRepository();
  await pumpRealApp(
    tester,
    location: '/campaigns/c1/characters/new',
    fakes: AppFakes(
      campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: CampaignRole.player)]),
      characters: characters,
      inventory: inventory,
      catalog: trinketCatalog(trinkets: trinkets),
    ),
  );
  await tester.enterText(find.byKey(const Key('wizard-name')), 'Merlina');
  await tester.pumpAndSettle();
  await trinketNext(tester);
  await trinketTap(tester, find.byKey(Key('race-$race')));
  if (subrace != null) await trinketTap(tester, find.byKey(Key('subrace-$subrace')));
  await trinketNext(tester);
  await trinketTap(tester, find.byKey(const Key('class-fighter')));
  await trinketNext(tester);
  await typeWizardScores(tester);
  await trinketNext(tester);
  if (background != null) await trinketBackground(tester, background);
  await trinketTap(tester, find.byKey(const Key('skill-athletics')));
  await trinketTap(tester, find.byKey(const Key('skill-survival')));
  return TrinketSetup(characters, inventory);
}

Future<void> trinketBackground(WidgetTester tester, String name) async {
  await trinketTap(tester, find.byKey(const Key('wizard-background')));
  await trinketTap(tester, find.text(name).last);
}

SelectionState languageState(WidgetTester tester, String language) {
  final grid = find.ancestor(
    of: find.byKey(Key('lang-$language')),
    matching: find.byType(SelectionGrid),
  );
  return tester.widget<SelectionGrid>(grid.first).items.singleWhere((i) => i.id == language).state;
}

String languagesCounter(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('wizard-languages-counter'))).data!;

Future<void> trinketSubmit(WidgetTester tester) async {
  while (find.byKey(const Key('wizard-submit')).evaluate().isEmpty) {
    await trinketNext(tester);
  }
  await trinketTap(tester, find.byKey(const Key('wizard-submit')));
}

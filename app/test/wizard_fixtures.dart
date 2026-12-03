import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/dice/data/dice_controller.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart' show AbilityScoreMethod;
import 'package:opentrpg_dnd5e/session/campaign_rules.dart';
import 'package:opentrpg_dnd5e/characters/ui/wizard/character_wizard_page.dart';

import 'dice_test.dart' show SequenceRandom;
import 'helpers/app_pump.dart';
import 'helpers/catalog_fakes.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';
import 'helpers/item_fakes.dart';
import 'helpers/wizard_score_helpers.dart';
import 'wizard_catalog_fixtures.dart';

export 'helpers/catalog_creation_fake.dart';
export 'helpers/wizard_score_helpers.dart';

class WizardSetup {
  WizardSetup(this.tester, this.router, this.characters, this.inventory);

  final WidgetTester tester;
  final GoRouter router;
  final FakeCharactersRepository characters;
  final FakeInventoryRepository inventory;

  ProviderContainer get container =>
      ProviderScope.containerOf(tester.element(find.byType(CharacterWizardPage)));
}

Future<WizardSetup> pumpWizard(
  WidgetTester tester, {
  bool structured = false,
  CampaignRole role = CampaignRole.player,
  String location = '/campaigns/c1/characters/new',
  int face = 4,
  Size size = const Size(800, 2400),
  List<AbilityScoreMethod> methods = const [],
  CampaignRules? rules,
}) async {
  final characters = FakeCharactersRepository(isDm: role.isAtLeastDm);
  if (rules != null) characters.campaignRulesById['c1'] = rules;
  final inventory = FakeInventoryRepository();
  final router = await pumpRealApp(
    tester,
    location: location,
    size: size,
    fakes: AppFakes(
      campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: role)]),
      characters: characters,
      inventory: inventory,
      catalog: wizardCatalog(structured: structured)..abilityScoreMethodList = methods,
      campaignItems: FakeCampaignItemsRepository(
        srd: [
          makeItem(id: 'dagger', name: 'Dagger', costCp: 200),
          makeItem(id: 'rope', name: 'Rope', costCp: 100),
        ],
      ),
    ),
    overrides: [diceRandomProvider.overrideWithValue(SequenceRandom.always(face))],
  );
  return WizardSetup(tester, router, characters, inventory);
}

Future<void> wizardTap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> wizardNext(WidgetTester tester) async {
  await wizardTap(tester, find.byKey(const Key('wizard-next')));
  if (find.byKey(const Key('step-personality')).evaluate().isNotEmpty) {
    await wizardTap(tester, find.byKey(const Key('wizard-next')));
  }
}

Future<void> wizardName(WidgetTester tester, [String name = 'Merlina']) async {
  await tester.enterText(find.byKey(const Key('wizard-name')), name);
  await tester.pumpAndSettle();
}

Future<void> wizardPlus(WidgetTester tester, String ability, int times) async {
  for (var i = 0; i < times; i++) {
    await wizardTap(tester, find.byKey(Key('wizard-pb-plus-$ability')));
  }
}

Future<void> wizardToBackground(WidgetTester tester, {String classIndex = 'wizard'}) async {
  await wizardName(tester);
  await wizardNext(tester);
  await wizardTap(tester, find.byKey(const Key('race-elf')));
  await wizardTap(tester, find.byKey(const Key('subrace-high-elf')));
  await wizardNext(tester);
  await wizardTap(tester, find.byKey(Key('class-$classIndex')));
  await wizardNext(tester);
  await typeWizardScores(tester, wizardTypedScores);
  await wizardNext(tester);
}

const wizardArgs = (campaignId: 'c1', ownerUserId: null);

const wizardTypedScores = {'str': 8, 'dex': 14, 'con': 13, 'int': 15, 'wis': 8, 'cha': 8};

String wizardText(WidgetTester tester, String key) =>
    tester.widget<Text>(find.byKey(Key(key))).data!;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:opentrpg_core/core/auth/auth_controller.dart';
import 'package:opentrpg_core/core/auth/auth_state.dart';
import 'package:opentrpg_core/core/router/app_router.dart';
import 'package:opentrpg_core/core/storage/local_preferences.dart';
import 'package:opentrpg_core/features/campaigns/data/campaigns_repository.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/characters/ui/character_page.dart';
import 'package:opentrpg_core/features/dice/data/dice_controller.dart';
import 'package:opentrpg_core/features/items/data/inventory_repository.dart';
import 'package:opentrpg_dnd5e/catalog/data/beast_models.dart';
import 'package:opentrpg_dnd5e/catalog/data/catalog_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'dice_test.dart' show SequenceRandom;
import 'helpers/catalog_fakes.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';
import 'helpers/item_fakes.dart';
import 'helpers/motion.dart';

const wolfCompanion = Beast(
  index: 'wolf',
  name: 'Wolf',
  size: 'Medium',
  challengeRating: 0.25,
  challengeRatingText: '1/4',
  armorClass: 13,
  hitPoints: 11,
  speeds: {'walk': 40},
);

const catCompanion = Beast(
  index: 'cat',
  name: 'Cat',
  size: 'Tiny',
  challengeRating: 0,
  challengeRatingText: '0',
  armorClass: 12,
  hitPoints: 2,
  speeds: {'walk': 40, 'climb': 30},
);

const boarCompanion = Beast(
  index: 'boar',
  name: 'Boar',
  size: 'Medium',
  challengeRating: 0.25,
  challengeRatingText: '1/4',
  armorClass: 11,
  hitPoints: 11,
  speeds: {'walk': 40},
);

const bearCompanion = Beast(
  index: 'brown-bear',
  name: 'Brown Bear',
  size: 'Large',
  challengeRating: 1,
  challengeRatingText: '1',
  armorClass: 11,
  hitPoints: 34,
  speeds: {'walk': 40, 'climb': 30},
);

FakeCharactersRepository repoCompanion({Map<String, dynamic>? companion, bool isDm = false}) =>
    FakeCharactersRepository(
      isDm: isDm,
      characters: [
        {
          ...makeCharacterJson(
            status: 'Active',
            classes: [
              {
                'classIndex': 'ranger',
                'className': 'Ranger',
                'subclassIndex': 'compas-ejemplo-guardian',
                'subclassName': 'Guardián de ejemplo',
                'level': 3,
                'order': 0,
              },
            ],
            combat: makeCombatJson(),
          ),
          'companionFeature': makeCompanionFeatureJson(),
          'companionPending': companion == null,
          'companion': ?companion,
        },
      ],
    );

Future<void> pumpCompanion(
  WidgetTester tester, {
  required FakeCharactersRepository characters,
  FakeCatalogRepository? catalog,
  CampaignRole role = CampaignRole.player,
  String tab = 'combat',
}) async {
  SharedPreferences.setMockInitialValues({
    'character.ch1.tab': tab,
    'character.ch1.combatSection': 'more',
  });
  final prefs = await SharedPreferences.getInstance();
  final router = GoRouter(
    initialLocation: '/characters/ch1',
    routes: [
      GoRoute(
        path: AppRoutes.characterDetail,
        builder: (_, state) => CharacterPage(characterId: state.pathParameters['id']!),
      ),
    ],
  );
  addTearDown(router.dispose);
  tester.view.physicalSize = const Size(800, 7000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        dnd5eSystemsOverride(),
        authControllerProvider.overrideWith(() => FixedAuthController(AuthSignedIn(makeUser()))),
        campaignsRepositoryProvider.overrideWithValue(
          FakeCampaignsRepository(campaigns: [makeCampaign(myRole: role)]),
        ),
        ...fakeCharactersOverrides(characters),
        inventoryRepositoryProvider.overrideWithValue(FakeInventoryRepository()),
        catalogRepositoryProvider.overrideWithValue(
          catalog ??
              FakeCatalogRepository(
                beastList: const [wolfCompanion, catCompanion, boarCompanion, bearCompanion],
              ),
        ),
        diceRandomProvider.overrideWithValue(SequenceRandom.always(14)),
        localPreferencesProvider.overrideWithValue(prefs),
      ],
      child: MaterialApp.router(routerConfig: router, builder: reducedMotionBuilder),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> tapCompanion(WidgetTester tester, String key) async {
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

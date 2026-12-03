import 'package:material_ui/material_ui.dart' hide Page;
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
import 'package:opentrpg_dnd5e/catalog/data/catalog_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'dice_test.dart' show SequenceRandom;
import 'helpers/catalog_fakes.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';
import 'helpers/item_fakes.dart';
import 'helpers/motion.dart';

Future<SharedPreferences> layoutPump(
  WidgetTester tester, {
  required FakeCharactersRepository characters,
  FakeCatalogRepository? catalog,
  SharedPreferences? prefs,
  CampaignRole role = CampaignRole.player,
}) async {
  if (prefs == null) {
    SharedPreferences.setMockInitialValues({'character.ch1.mainView': 'combat'});
    prefs = await SharedPreferences.getInstance();
  }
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
        catalogRepositoryProvider.overrideWithValue(catalog ?? FakeCatalogRepository()),
        diceRandomProvider.overrideWithValue(SequenceRandom.always(10)),
        localPreferencesProvider.overrideWithValue(prefs),
      ],
      child: MaterialApp.router(routerConfig: router, builder: reducedMotionBuilder),
    ),
  );
  await tester.pumpAndSettle();
  return prefs;
}

Future<void> layoutTap(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

FakeCharactersRepository layoutRepo({
  Map<String, dynamic>? combat,
  List<Map<String, dynamic>> spells = const [],
  List<Map<String, dynamic>> spellcasting = const [],
}) {
  final json = makeCharacterJson(
    status: 'Active',
    spells: spells,
    combat: combat ?? makeCombatJson(),
  );
  if (spellcasting.isNotEmpty) {
    (json['sheet'] as Map<String, dynamic>)['spellcasting'] = spellcasting;
  }
  return FakeCharactersRepository(characters: [json]);
}

Map<String, dynamic> layoutResource(
  String id,
  String name, {
  String? key,
  int max = 1,
  int used = 0,
  String recharge = 'LongRest',
  String? sourceKind,
  String? sourceIndex,
  String? sourceDescription,
}) => {
  'id': id,
  'key': ?key,
  'name': name,
  'max': max,
  'used': used,
  'recharge': recharge,
  'isAuto': true,
  'sourceKind': ?sourceKind,
  'sourceIndex': ?sourceIndex,
  'sourceDescription': ?sourceDescription,
};

bool layoutSelected(WidgetTester tester, String section) {
  final bar = tester.widget<TabBar>(find.byKey(const Key('combat-tabs')));
  return bar.tabs[bar.controller!.index].key == Key('combat-tab-$section');
}

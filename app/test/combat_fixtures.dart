import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:opentrpg_core/features/activity/activity_repository.dart';
import 'package:opentrpg_core/core/auth/auth_controller.dart';
import 'package:opentrpg_core/core/auth/auth_state.dart';
import 'package:opentrpg_core/core/router/app_router.dart';
import 'package:opentrpg_core/core/theme/big_number.dart';
import 'package:opentrpg_core/core/storage/local_preferences.dart';
import 'package:opentrpg_core/features/campaigns/data/campaigns_repository.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/characters/ui/character_page.dart';
import 'package:opentrpg_core/features/dice/data/dice_controller.dart';
import 'package:opentrpg_core/features/items/data/inventory_repository.dart';
import 'package:opentrpg_dnd5e/catalog/data/catalog_repository.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/vitals_section.dart' show ConditionsPanel;
import 'package:shared_preferences/shared_preferences.dart';

import 'dice_test.dart' show SequenceRandom;
import 'helpers/app_pump.dart';
import 'helpers/catalog_fakes.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';
import 'helpers/item_fakes.dart';
import 'helpers/motion.dart';

Future<void> pumpCombat(
  WidgetTester tester, {
  required FakeCharactersRepository characters,
  CampaignRole role = CampaignRole.player,
  FakeCatalogRepository? catalog,
  FakeInventoryRepository? inventory,
  int face = 14,
  bool startInCombat = true,
  SharedPreferences? prefs,
  String location = '/characters/ch1',
  FakeActivityRepository? activity,
  List<Override> overrides = const [],
}) async {
  if (prefs == null) {
    SharedPreferences.setMockInitialValues({if (startInCombat) 'character.ch1.mainView': 'combat'});
    prefs = await SharedPreferences.getInstance();
  }
  final router = GoRouter(
    initialLocation: location,
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(body: Text('inicio')),
      ),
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
        inventoryRepositoryProvider.overrideWithValue(inventory ?? FakeInventoryRepository()),
        catalogRepositoryProvider.overrideWithValue(catalog ?? FakeCatalogRepository()),
        diceRandomProvider.overrideWithValue(SequenceRandom.always(face)),
        activityRepositoryProvider.overrideWithValue(activity ?? FakeActivityRepository()),
        localPreferencesProvider.overrideWithValue(prefs),
        ...overrides,
      ],
      child: MaterialApp.router(routerConfig: router, builder: reducedMotionBuilder),
    ),
  );
  await tester.pumpAndSettle();
}

String statesCombat(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('states-summary'))).data ?? '';

Finder chipCombat(String key) =>
    find.descendant(of: find.byType(ConditionsPanel), matching: find.byKey(Key(key)));

FakeCharactersRepository repoCombat({
  Map<String, dynamic>? combat,
  int hp = 20,
  int temp = 3,
  List<Map<String, dynamic>>? classes,
  String? ownerUserId = 'u1',
  int inspirationMax = 1,
}) => FakeCharactersRepository(
  characters: [
    makeCharacterJson(
      status: 'Active',
      ownerUserId: ownerUserId,
      hitPointsCurrent: hp,
      temporaryHitPoints: temp,
      classes: classes,
      combat: combat ?? makeCombatJson(),
      inspirationMax: inspirationMax,
    ),
  ],
);

Future<void> tapCombat(WidgetTester tester, Object key) async {
  final finder = key is Finder ? key : find.byKey(Key(key as String));
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

final conditionsCatalogCombat = FakeCatalogRepository(
  conditionList: const [
    Condition(index: 'poisoned', name: 'Poisoned'),
    Condition(index: 'prone', name: 'Prone'),
    Condition(index: 'exhaustion', name: 'Exhaustion'),
  ],
);

class AdapterCombat implements HttpClientAdapter {
  Object? body;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Finder hpShown(int current, int max) => find.byWidgetPredicate(
  (w) =>
      w is Row &&
      w.children.length > 1 &&
      w.children.whereType<Semantics>().any(
        (s) => s.child is BigNumber && (s.child! as BigNumber).value == '$current',
      ) &&
      w.children.whereType<KeyedSubtree>().any(
        (k) => k.child is Text && (k.child as Text).textSpan?.toPlainText() == ' / $max',
      ),
);

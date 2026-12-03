import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/dice/data/dice_controller.dart';
import 'package:opentrpg_dnd5e/session/campaign_rules.dart';

import 'dice_test.dart' show SequenceRandom;
import 'helpers/app_pump.dart';
import 'helpers/catalog_fakes.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';

Map<String, dynamic> levelUpCharacterJson({
  int? pendingLevelUpTo = 3,
  List<Object>? choices,
  Map<String, dynamic> sheetExtra = const {},
}) => makeCharacterJson(
  status: 'Active',
  sheetExtra: sheetExtra,
  pendingLevelUpTo: pendingLevelUpTo,
  combat: makeCombatJson(),
  classes: [
    {'classIndex': 'fighter', 'className': 'Fighter', 'level': (pendingLevelUpTo ?? 3) - 1},
  ],
  breakdowns: {
    'ability.str': makeBreakdownJson([('base', 'Base', 17), ('race', 'Humano', 2)]),
  },
)..['choices'] = choices ?? const <Object>[];

DioException levelUpProblem(int status, String detail) {
  final options = RequestOptions(path: '/api/v1/systems/dnd5e/characters/ch1/level-up');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response<dynamic>(
      requestOptions: options,
      statusCode: status,
      data: {'title': 'Conflicto.', 'status': status, 'detail': detail},
    ),
  );
}

Future<({FakeCharactersRepository characters, GoRouter router})> pumpLevelUp(
  WidgetTester tester, {
  required Map<String, dynamic> plan,
  Map<String, dynamic>? character,
  String location = '/characters/ch1/level-up',
  int face = 6,
  FakeCatalogRepository? catalog,
  Size? size,
  bool isDm = false,
  CampaignRules? rules,
}) async {
  final characters = FakeCharactersRepository(
    characters: [character ?? levelUpCharacterJson()],
    isDm: isDm,
  );
  characters.levelUpPlans[''] = plan;
  if (rules != null) characters.campaignRulesById['c1'] = rules;
  final fakes = AppFakes(
    campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: CampaignRole.player)]),
    characters: characters,
    catalog: catalog,
  );
  final router = await pumpRealApp(
    tester,
    location: location,
    fakes: fakes,
    size: size ?? const Size(800, 2400),
    overrides: [diceRandomProvider.overrideWithValue(SequenceRandom.always(face))],
  );
  return (characters: characters, router: router);
}

Future<void> levelUpTap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> levelUpTapKey(WidgetTester tester, String key) =>
    levelUpTap(tester, find.byKey(Key(key)));

Future<void> levelUpNext(WidgetTester tester) => levelUpTapKey(tester, 'levelup-next');

Future<void> levelUpWriteHp(WidgetTester tester, String value) async {
  await tester.enterText(find.byKey(const Key('levelup-hp-field')), value);
  await tester.pumpAndSettle();
}

Finder levelUpError(String text) => find.byWidgetPredicate(
  (w) => w is Text && w.key == const Key('levelup-error') && w.data == text,
);

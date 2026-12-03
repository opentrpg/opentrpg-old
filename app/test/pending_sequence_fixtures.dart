import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fake_realtime_hub.dart';
import 'helpers/fakes.dart';

const sequenceInvalidRoute = '/characters/ch1/invalid-choices';
const sequencePrepareRoute = '/characters/ch1/prepare-spells';
const sequenceRollsRoute = '/characters/ch1/rest-rolls';
const sequencePlayerRoute = '/campaigns/c1/player';

Map<String, dynamic> sequenceInvalidFeat() => {
  'replaceKey': 'replace.grappler',
  'classIndex': 'fighter',
  'key': 'asi',
  'level': 4,
  'setId': 'feats',
  'item': {'index': 'grappler', 'name': 'Grappler'},
  'reason': 'Requiere Fuerza 13.',
};

Map<String, dynamic> sequenceInvalidStyle() => {
  'replaceKey': 'replace.dueling',
  'classIndex': 'fighter',
  'key': 'fighting-style',
  'level': 1,
  'setId': 'fighting-styles',
  'item': {'index': 'dueling', 'name': 'Dueling'},
  'reason': 'Necesitas un arma cuerpo a cuerpo.',
};

Map<String, dynamic> sequenceOption(String index, String name, {Map<String, dynamic>? increase}) =>
    {
      'index': index,
      'name': name,
      'description': ['$name description.'],
      'eligible': true,
      'abilityIncrease': increase,
    };

Map<String, dynamic> sequenceReplaceChoice(
  String key,
  String name,
  String kind,
  List<Map<String, dynamic>> options,
) => {
  'key': key,
  'name': name,
  'kind': kind,
  'choose': 1,
  'required': 1,
  'replace': null,
  'cumulative': false,
  'note': 'Ya no cumples sus requisitos.',
  'freeText': false,
  'options': options,
  'known': <Object>[],
};

Map<String, dynamic> sequenceInvalidPlan() => {
  'characterId': 'ch1',
  'invalid': [sequenceInvalidFeat(), sequenceInvalidStyle()],
  'choices': [
    sequenceReplaceChoice('replace.grappler', 'Sustituir «Grappler»', 'AsiOrFeat', [
      sequenceOption(
        'sturdy',
        'Sturdy',
        increase: {
          'amount': 1,
          'from': ['str', 'con'],
        },
      ),
    ]),
    sequenceReplaceChoice('replace.dueling', 'Sustituir «Dueling»', 'OptionSet', [
      sequenceOption('defense', 'Defense'),
      sequenceOption('archery', 'Archery'),
    ]),
  ],
};

Map<String, dynamic> sequencePortent({bool pending = true, List<int> rolls = const []}) => {
  'id': 'r-portent',
  'key': 'portent',
  'name': 'Portent',
  'max': 2,
  'used': 0,
  'recharge': 'LongRest',
  'isAuto': true,
  'rollOnRest': {'dice': 'd20', 'count': 2, 'rest': 'long'},
  'rolls': rolls,
  'rollsPending': pending,
};

Map<String, dynamic> sequenceStylePlan() => {
  ...sequenceInvalidPlan(),
  'invalid': [sequenceInvalidStyle()],
  'choices': [(sequenceInvalidPlan()['choices'] as List)[1]],
};

Map<String, dynamic> sequenceCharacter({
  List<Map<String, dynamic>> invalid = const [],
  bool rollsPending = false,
  bool preparation = false,
  int? pendingLevelUpTo,
  List<Map<String, dynamic>>? resources,
}) {
  final portent = resources ?? [if (rollsPending) sequencePortent()];
  return makeCharacterJson(
    status: 'Active',
    combat: makeCombatJson(resources: portent),
    resources: portent,
    classes: [
      {'classIndex': 'wizard', 'className': 'Wizard', 'level': 4},
    ],
    invalidChoices: invalid,
    restRollsPending: rollsPending,
    spellPreparationPending: preparation,
    spellPreparationReason: preparation ? 'LongRest' : null,
    pendingLevelUpTo: pendingLevelUpTo,
  );
}

Future<({FakeCharactersRepository characters, FakeRealtimeHub hub, GoRouter router})> sequencePump(
  WidgetTester tester,
  Map<String, dynamic> character, {
  String location = sequencePlayerRoute,
  Map<String, dynamic>? plan,
}) async {
  final characters = FakeCharactersRepository(characters: [character]);
  characters.invalidPlans['ch1'] = plan ?? sequenceInvalidPlan();
  characters.preparations['ch1'] = makePreparationJson();
  final hub = FakeRealtimeHub();
  final router = await pumpRealApp(
    tester,
    location: location,
    realtime: hub,
    fakes: AppFakes(
      campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: CampaignRole.player)]),
      characters: characters,
    ),
  );
  return (characters: characters, hub: hub, router: router);
}

Future<void> sequenceTap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> sequenceTapKey(WidgetTester tester, String key) =>
    sequenceTap(tester, find.byKey(Key(key)));

Future<void> sequenceOpen(WidgetTester tester, String kind) =>
    sequenceTapKey(tester, 'todo-open-$kind:ch1');

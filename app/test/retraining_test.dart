import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';

const _route = '/characters/ch1/retraining';

Map<String, dynamic> _plan() => {
  'characterId': 'ch1',
  'choices': [
    {
      'choiceId': 'choice-4',
      'classIndex': 'fighter',
      'level': 4,
      'asi': {'str': 2},
      'abilityScores': {'str': 14, 'dex': 12, 'con': 14, 'int': 10, 'wis': 10, 'cha': 10},
      'abilityMax': {'str': 20, 'dex': 20, 'con': 20, 'int': 20, 'wis': 20, 'cha': 20},
      'feats': [
        {
          'index': 'sturdy',
          'name': 'Sturdy',
          'description': ['Sturdy description.'],
          'eligible': true,
          'abilityIncrease': {
            'amount': 1,
            'from': ['str', 'con'],
          },
        },
        {
          'index': 'grappler',
          'name': 'Grappler',
          'description': ['Grappler description.'],
          'eligible': false,
          'reason': 'Requiere Fuerza 13.',
        },
      ],
    },
  ],
};

Map<String, dynamic> _character() => makeCharacterJson(
  status: 'Active',
  classes: [
    {'classIndex': 'fighter', 'className': 'Fighter', 'level': 4},
  ],
);

Future<FakeCharactersRepository> _pump(WidgetTester tester) async {
  final characters = FakeCharactersRepository(characters: [_character()]);
  characters.retrainPlans['ch1'] = _plan();
  await pumpRealApp(
    tester,
    location: _route,
    fakes: AppFakes(
      campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: CampaignRole.player)]),
      characters: characters,
    ),
  );
  return characters;
}

Future<void> _tapKey(WidgetTester tester, String key) async {
  final finder = find.byKey(Key(key));
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the character editor shows the improvements and opens their change', (tester) async {
    final json = {
      ..._character(),
      'choices': [
        {
          'id': 'choice-4',
          'classIndex': 'fighter',
          'level': 4,
          'key': 'asi',
          'kind': 'AsiOrFeat',
          'name': 'Ability Score Improvement',
          'asi': {'str': 2},
        },
      ],
    };
    final characters = FakeCharactersRepository(characters: [json]);
    characters.retrainPlans['ch1'] = _plan();
    await pumpRealApp(
      tester,
      location: '/characters/ch1/edit',
      fakes: AppFakes(
        campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: CampaignRole.player)]),
        characters: characters,
      ),
    );
    expect(find.text('Level 4: +2 Strength'), findsOneWidget);
    await _tapKey(tester, 'editor-retrain');
    expect(find.byKey(const Key('retraining')), findsOneWidget);
  });

  testWidgets('each improvement is headed by the server label with the class name', (tester) async {
    final characters = FakeCharactersRepository(characters: [_character()]);
    final plan = _plan();
    final choice = (plan['choices'] as List).single as Map<String, dynamic>;
    choice['classIndex'] = 'example-tinkerer';
    choice['label'] = 'Level 4 of Tinkerer';
    characters.retrainPlans['ch1'] = plan;
    await pumpRealApp(
      tester,
      location: _route,
      fakes: AppFakes(
        campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: CampaignRole.player)]),
        characters: characters,
      ),
    );
    expect(find.textContaining(RegExp('level 4 of tinkerer', caseSensitive: false)), findsOneWidget);
    expect(find.textContaining('example-tinkerer'), findsNothing);
  });

  testWidgets('the player swaps their +2 for a feat and sends it to the DM', (tester) async {
    final characters = await _pump(tester);
    expect(find.text('+2 Strength'), findsOneWidget);

    await _tapKey(tester, 'retrain-edit-choice-4');
    FilledButton confirm() => tester.widget<FilledButton>(find.byKey(const Key('retrain-confirm')));
    expect(confirm().onPressed, isNull);

    await _tapKey(tester, 'retrain-asi-str-minus');
    expect(confirm().onPressed, isNull);
    await _tapKey(tester, 'retrain-asi-dex-plus');
    expect(confirm().onPressed, isNotNull);

    await tester.tap(find.text('Feat'));
    await tester.pumpAndSettle();
    expect(find.text('Requiere Fuerza 13.'), findsOneWidget);
    await _tapKey(tester, 'retrain-feat-sturdy');
    expect(confirm().onPressed, isNull);
    await _tapKey(tester, 'retrain-ability-con');
    expect(confirm().onPressed, isNotNull);

    await _tapKey(tester, 'retrain-confirm');
    expect(characters.retrains.single, {
      'choiceId': 'choice-4',
      'feat': 'sturdy',
      'ability': 'con',
    });
    expect(find.text('Sent to the DM for approval'), findsOneWidget);
  });
}

import 'package:flutter/material.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/optional_rules.dart';
import 'package:opentrpg_dnd5e/session/campaign_rules.dart';

import 'content_packs_catalog_fixtures.dart';
import 'content_packs_fixtures.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';

const _settings = '/campaigns/c1/general/settings';

CampaignRules _rules() => CampaignRules.fromJson({
  'starterFeatsEnabled': false,
  'starterFeatsAvailable': false,
  'optionalRules': [
    {
      'index': 'heroic-inspiration',
      'kind': 'inspiration-pool',
      'name': 'Heroic inspiration',
      'description': 'Characters keep several inspiration points.',
      'source': 'srd',
      'parameters': [
        {'index': 'max', 'min': 1, 'max': 5, 'default': 3},
      ],
      'enabled': false,
      'values': <String, int>{},
    },
    {
      'index': 'desperation',
      'kind': 'desperation',
      'name': 'Desperation',
      'description': 'The DM hands out desperation points.',
      'source': 'srd',
      'parameters': <Object>[],
      'enabled': true,
      'values': <String, int>{},
    },
  ],
});

void main() {
  testWidgets('the owner turns a rule on and the whole list is saved with PUT', (tester) async {
    final characters = FakeCharactersRepository()..campaignRulesById['c1'] = _rules();
    await pumpPackApp(tester, location: _settings, characters: characters);

    expect(find.byKey(const Key('campaign-rules-starter-feats')), findsNothing);
    expect(find.text('Heroic inspiration'), findsOneWidget);
    expect(find.byKey(const Key('optional-rule-heroic-inspiration-max')), findsNothing);

    await tapByKey(tester, 'optional-rule-heroic-inspiration-switch');
    expect(characters.optionalRulesSaves.single, const [
      OptionalRuleChange(index: 'heroic-inspiration', enabled: true, values: {'max': 3}),
      OptionalRuleChange(index: 'desperation', enabled: true),
    ]);
    expect(characters.rulesSaves.single, (campaignId: 'c1', starterFeatsEnabled: false));

    await tapByKey(tester, 'optional-rule-heroic-inspiration-max-plus');
    expect(characters.optionalRulesSaves.last.first.toJson(), {
      'index': 'heroic-inspiration',
      'enabled': true,
      'values': {'max': 4},
    });
    expect(
      tester.widget<Text>(find.byKey(const Key('optional-rule-heroic-inspiration-max-value'))).data,
      '4',
    );
  });

  testWidgets('a refused save shows the error and keeps the rule as it was', (tester) async {
    final characters = FakeCharactersRepository()..campaignRulesById['c1'] = _rules();
    await pumpPackApp(tester, location: _settings, characters: characters);
    characters.error = dioError(403);

    await tapByKey(tester, 'optional-rule-desperation-switch');
    expect(find.text('Only the owner or a DM can change the campaign rules.'), findsOneWidget);
    final toggle = find.byKey(const Key('optional-rule-desperation-switch'));
    expect(tester.widget<SwitchListTile>(toggle).value, isTrue);
  });

  testWidgets('without optional rules nor starter feats nothing is shown', (tester) async {
    await pumpPackApp(tester, location: _settings, characters: FakeCharactersRepository());
    expect(find.byKey(const Key('optional-rule-desperation')), findsNothing);
    expect(find.byKey(const Key('campaign-rules-starter-feats')), findsNothing);
  });
}

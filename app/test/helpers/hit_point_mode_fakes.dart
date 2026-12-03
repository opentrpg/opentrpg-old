import 'package:opentrpg_dnd5e/session/campaign_rules.dart';

Map<String, dynamic> inventedHitPointModeJson(String kind, {bool allowed = true}) => {
  'index': 'test-$kind-way',
  'kind': kind,
  'name': kind == 'roll' ? 'Invented dice way' : 'Invented steady way',
  'language': 'en',
  'original': null,
  'source': 'test-pack',
  'allowed': allowed,
};

CampaignRules inventedHitPointRules({bool fixed = true, bool roll = true}) =>
    CampaignRules.fromJson({
      'optionalRules': <Object>[],
      'hitPointModes': [
        inventedHitPointModeJson('fixed', allowed: fixed),
        inventedHitPointModeJson('roll', allowed: roll),
      ],
    });

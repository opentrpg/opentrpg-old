import 'package:opentrpg_core/features/campaigns/domain/optional_rules.dart';

import '../../session/campaign_rules.dart';
import '../models.dart';
import '../models/json_support.dart';
import 'repository_base.dart';

mixin CharacterLevelUpApi on Dnd5eRepositoryBase {
  Future<CampaignRules> campaignRules(String campaignId) async =>
      CampaignRules.fromJson(await jsonRequest('GET', '$dnd5eRoot/campaigns/$campaignId/rules'));

  Future<CampaignRules> saveCampaignRules(
    String campaignId, {
    List<OptionalRuleChange>? optionalRules,
    List<String>? hitPointModes,
  }) async => CampaignRules.fromJson(
    await jsonRequest(
      'PUT',
      '$dnd5eRoot/campaigns/$campaignId/rules',
      data: {
        if (optionalRules != null) 'optionalRules': [for (final r in optionalRules) r.toJson()],
        'hitPointModes': ?hitPointModes,
      },
    ),
  );

  Future<LevelUpPlan> levelUpPlan(String id, {String? classIndex}) async {
    final response = await client.dio.get<Map<String, dynamic>>(
      '$dnd5eRoot/characters/$id/level-up',
      queryParameters: {'classIndex': ?classIndex},
    );
    return LevelUpPlan.fromJson(response.data!);
  }

  Future<void> markLevelGrantSeen(String id) async {
    await client.dio.post<void>('$dnd5eRoot/characters/$id/level-up/seen');
  }

  Future<List<LevelUpChoice>> restReplacements(String id, String kind) async {
    final response = await client.dio.get<Map<String, dynamic>>(
      '$dnd5eRoot/characters/$id/rest-replacements',
      queryParameters: {'kind': kind},
    );
    return jsonObjects(response.data?['choices'], LevelUpChoice.fromJson);
  }

  Future<CharacterDetail> applyLevelUp(String id, LevelUpRequest request) async =>
      CharacterDetail.fromJson(
        await jsonRequest('POST', '$dnd5eRoot/characters/$id/level-up', data: request.toJson()),
      );

  Future<SpellPreparation> spellPreparation(String id) async => SpellPreparation.fromJson(
    await jsonRequest('GET', '$dnd5eRoot/characters/$id/spell-preparation'),
  );

  Future<CharacterDetail> prepareSpells(String id, Map<String, List<String>> classes) async =>
      CharacterDetail.fromJson(
        await jsonRequest(
          'POST',
          '$dnd5eRoot/characters/$id/spell-preparation',
          data: {
            'classes': [
              for (final e in classes.entries) {'classIndex': e.key, 'spells': e.value},
            ],
          },
        ),
      );

  Future<CharacterDetail> keepSpellPreparation(String id) async => CharacterDetail.fromJson(
    await jsonRequest('POST', '$dnd5eRoot/characters/$id/spell-preparation/keep'),
  );
}

import 'package:opentrpg_core/features/campaigns/domain/optional_rules.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';
import 'package:opentrpg_dnd5e/session/campaign_rules.dart';

import 'fakes.dart';
import 'character_fakes_base.dart';
import 'character_fakes_change_json.dart';

mixin FakeChangeRequestOps on FakeCharactersBase {
  final Map<String, CampaignRules> campaignRulesById = {};

  final List<({String campaignId, bool starterFeatsEnabled})> rulesSaves = [];

  final List<List<OptionalRuleChange>> optionalRulesSaves = [];

  final List<List<String>> hitPointModesSaves = [];

  @override
  Future<CampaignRules> campaignRules(String campaignId) async {
    return campaignRulesById[campaignId] ?? const CampaignRules();
  }

  @override
  Future<CampaignRules> saveCampaignRules(
    String campaignId, {
    required bool starterFeatsEnabled,
    List<OptionalRuleChange>? optionalRules,
    List<String>? hitPointModes,
  }) async {
    failIfConfigured();
    rulesSaves.add((campaignId: campaignId, starterFeatsEnabled: starterFeatsEnabled));
    if (optionalRules != null) optionalRulesSaves.add(optionalRules);
    if (hitPointModes != null) hitPointModesSaves.add(hitPointModes);
    final old = campaignRulesById[campaignId] ?? const CampaignRules();
    final changes = {for (final c in optionalRules ?? const <OptionalRuleChange>[]) c.index: c};
    return campaignRulesById[campaignId] = CampaignRules(
      starterFeatsEnabled: starterFeatsEnabled,
      starterFeatsAvailable: old.starterFeatsAvailable,
      optionalRules: [
        for (final r in old.optionalRules)
          if (changes[r.index] case final OptionalRuleChange c)
            r.copyWith(enabled: c.enabled, values: c.values)
          else
            r,
      ],
      hitPointModes: [
        for (final m in old.hitPointModes)
          hitPointModes == null
              ? m
              : m.copyWith(allowed: hitPointModes.contains(kindOfHpMode(m.mode))),
      ],
    );
  }

  @override
  Future<ChangeRequest> changeRequest(String id) async {
    failIfConfigured();
    return requests.firstWhere((r) => r.id == id, orElse: () => throw dioError(404));
  }

  @override
  Future<List<ChangeRequest>> changeRequests(
    String campaignId, {
    ChangeRequestStatus? status,
  }) async {
    failIfConfigured();
    return [
      for (final r in requests)
        if (r.campaignId == campaignId &&
            (status == null || r.status == status) &&
            (isDm || r.requestedByUserId == currentUserId))
          r,
    ];
  }

  ChangeRequest _resolve(String id, ChangeRequestStatus status, String? comment) {
    final index = requests.indexWhere((r) => r.id == id);
    if (index < 0) throw dioError(404);
    final old = requests[index];
    if (!old.isPending) throw dioError(409);
    final json = makeChangeRequestJson(
      id: old.id,
      characterId: old.characterId,
      requestedByUserId: old.requestedByUserId,
      type: old.type.apiValue,
      payload: old.payload,
      status: status.apiValue,
    )..['comment'] = comment;
    requests[index] = ChangeRequest.fromJson(json);
    return requests[index];
  }

  final List<({String id, String? comment})> approvals = [];
  final List<({String id, String comment})> rejections = [];
  final List<String> cancellations = [];

  @override
  Future<ChangeRequest> approve(String id, {String? comment}) async {
    failIfConfigured();
    approvals.add((id: id, comment: comment));
    final request = _resolve(id, ChangeRequestStatus.approved, comment);
    final name = request.payload['name'];
    if (name is String && characterJsons.containsKey(request.characterId)) {
      characterJsons[request.characterId]!['name'] = name;
    }
    return request;
  }

  @override
  Future<ChangeRequest> reject(String id, {required String comment}) async {
    failIfConfigured();
    rejections.add((id: id, comment: comment));
    return _resolve(id, ChangeRequestStatus.rejected, comment);
  }

  @override
  Future<ChangeRequest> cancel(String id) async {
    failIfConfigured();
    cancellations.add(id);
    return _resolve(id, ChangeRequestStatus.cancelled, null);
  }
}

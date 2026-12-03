import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/features/campaigns/domain/optional_rules.dart';
import 'package:opentrpg_core/features/content_packs/data/campaign_content_packs_controller.dart';

import '../characters/dnd5e_characters_repository.dart';
import '../characters/models.dart' show HpMode;
import 'hit_point_modes.dart';

export 'hit_point_modes.dart';

const starterFeatsRuleKind = 'starterFeats';

class CampaignRules {
  const CampaignRules({this.optionalRules = const [], this.hitPointModes = const []});

  factory CampaignRules.fromJson(Map<String, dynamic> json) => CampaignRules(
    optionalRules: optionalRulesFromJson(json['optionalRules']),
    hitPointModes: hitPointModesFromJson(json['hitPointModes']),
  );

  final List<OptionalRule> optionalRules;

  final List<HitPointMode> hitPointModes;

  List<HitPointMode> get allowedHitPointModes => allowedModesOf(hitPointModes);

  bool get isEmpty => optionalRules.isEmpty && hitPointModes.isEmpty;

  bool get offersStarterFeat =>
      optionalRules.any((r) => r.kind == starterFeatsRuleKind && r.enabled);
}

class CampaignRulesController extends AsyncNotifier<CampaignRules> {
  CampaignRulesController(this.campaignId);

  final String campaignId;

  @override
  Future<CampaignRules> build() {
    ref.watch(campaignContentPacksControllerProvider(campaignId).select((v) => v.value));
    return ref.read(dnd5eCharactersRepositoryProvider).campaignRules(campaignId);
  }

  Future<void> setOptionalRules(List<OptionalRule> rules) async {
    state = AsyncData(
      await ref
          .read(dnd5eCharactersRepositoryProvider)
          .saveCampaignRules(campaignId, optionalRules: optionalRuleChanges(rules)),
    );
  }

  Future<void> setHitPointModes(Set<HpMode> modes) async {
    state = AsyncData(
      await ref
          .read(dnd5eCharactersRepositoryProvider)
          .saveCampaignRules(
            campaignId,
            hitPointModes: [
              for (final m in HpMode.values)
                if (modes.contains(m)) kindOfHpMode(m),
            ],
          ),
    );
  }
}

final campaignRulesControllerProvider = AsyncNotifierProvider.autoDispose
    .family<CampaignRulesController, CampaignRules, String>(
      CampaignRulesController.new,
      retry: (retryCount, error) => null,
    );

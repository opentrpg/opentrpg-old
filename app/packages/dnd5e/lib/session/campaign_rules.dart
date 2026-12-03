import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/features/campaigns/domain/optional_rules.dart';
import 'package:opentrpg_core/features/content_packs/data/campaign_content_packs_controller.dart';

import '../characters/dnd5e_characters_repository.dart';
import '../characters/models.dart' show HpMode;
import 'hit_point_modes.dart';

export 'hit_point_modes.dart';

class CampaignRules {
  const CampaignRules({
    this.starterFeatsEnabled = false,
    this.starterFeatsAvailable = false,
    this.optionalRules = const [],
    this.hitPointModes = const [],
  });

  factory CampaignRules.fromJson(Map<String, dynamic> json) => CampaignRules(
    starterFeatsEnabled: json['starterFeatsEnabled'] as bool? ?? false,
    starterFeatsAvailable: json['starterFeatsAvailable'] as bool? ?? false,
    optionalRules: optionalRulesFromJson(json['optionalRules']),
    hitPointModes: hitPointModesFromJson(json['hitPointModes']),
  );

  final bool starterFeatsEnabled;

  final bool starterFeatsAvailable;

  final List<OptionalRule> optionalRules;

  final List<HitPointMode> hitPointModes;

  List<HitPointMode> get allowedHitPointModes => allowedModesOf(hitPointModes);

  bool get isEmpty => !starterFeatsAvailable && optionalRules.isEmpty && hitPointModes.isEmpty;

  bool get offersStarterFeat => starterFeatsEnabled && starterFeatsAvailable;
}

class CampaignRulesController extends AsyncNotifier<CampaignRules> {
  CampaignRulesController(this.campaignId);

  final String campaignId;

  @override
  Future<CampaignRules> build() {
    ref.watch(campaignContentPacksControllerProvider(campaignId).select((v) => v.value));
    return ref.read(dnd5eCharactersRepositoryProvider).campaignRules(campaignId);
  }

  Future<void> setStarterFeats(bool enabled) async {
    state = AsyncData(
      await ref
          .read(dnd5eCharactersRepositoryProvider)
          .saveCampaignRules(campaignId, starterFeatsEnabled: enabled),
    );
  }

  Future<void> setOptionalRules(List<OptionalRule> rules) async {
    final current = state.value ?? const CampaignRules();
    state = AsyncData(
      await ref
          .read(dnd5eCharactersRepositoryProvider)
          .saveCampaignRules(
            campaignId,
            starterFeatsEnabled: current.starterFeatsEnabled,
            optionalRules: optionalRuleChanges(rules),
          ),
    );
  }

  Future<void> setHitPointModes(Set<HpMode> modes) async {
    final current = state.value ?? const CampaignRules();
    state = AsyncData(
      await ref
          .read(dnd5eCharactersRepositoryProvider)
          .saveCampaignRules(
            campaignId,
            starterFeatsEnabled: current.starterFeatsEnabled,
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

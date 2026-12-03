import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/features/content_packs/data/campaign_content_packs_controller.dart';

import '../characters/dnd5e_characters_repository.dart';

class CampaignRules {
  const CampaignRules({this.starterFeatsEnabled = false, this.starterFeatsAvailable = false});

  factory CampaignRules.fromJson(Map<String, dynamic> json) => CampaignRules(
    starterFeatsEnabled: json['starterFeatsEnabled'] as bool? ?? false,
    starterFeatsAvailable: json['starterFeatsAvailable'] as bool? ?? false,
  );

  final bool starterFeatsEnabled;

  final bool starterFeatsAvailable;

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
}

final campaignRulesControllerProvider = AsyncNotifierProvider.autoDispose
    .family<CampaignRulesController, CampaignRules, String>(
      CampaignRulesController.new,
      retry: (retryCount, error) => null,
    );

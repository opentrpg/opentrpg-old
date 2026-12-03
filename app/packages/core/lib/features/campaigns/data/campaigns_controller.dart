import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/server/app_session_epoch.dart';
import '../domain/campaign_models.dart';
import 'campaigns_repository.dart';

export 'campaign_detail_controller.dart';
export 'my_invitations_controller.dart';

class CampaignRoleCache extends Notifier<Map<String, CampaignRole>> {
  @override
  Map<String, CampaignRole> build() {
    ref.watch(appSessionEpochProvider);
    return const {};
  }

  void remember(String campaignId, CampaignRole role) {
    if (state[campaignId] == role) return;
    state = {...state, campaignId: role};
  }

  void rememberAll(Iterable<CampaignSummary> campaigns) {
    final next = {...state, for (final c in campaigns) c.id: c.myRole};
    if (next.length == state.length && next.entries.every((e) => state[e.key] == e.value)) return;
    state = next;
  }
}

final campaignRoleCacheProvider = NotifierProvider<CampaignRoleCache, Map<String, CampaignRole>>(
  CampaignRoleCache.new,
);

class CampaignsController extends AsyncNotifier<List<CampaignSummary>> {
  CampaignsRepository get _repository => ref.read(campaignsRepositoryProvider);

  @override
  Future<List<CampaignSummary>> build() async {
    ref.watch(appSessionEpochProvider);
    return _remember(await _repository.list());
  }

  List<CampaignSummary> _remember(List<CampaignSummary> list) {
    ref.read(campaignRoleCacheProvider.notifier).rememberAll(list);
    return list;
  }

  Future<void> reload() async {
    state = await AsyncValue.guard(() async => _remember(await _repository.list()));
  }

  Future<CampaignDetail> create({
    required String name,
    required String description,
    String? systemId,
  }) async {
    final created = await _repository.create(
      name: name,
      description: description,
      systemId: systemId,
    );
    await reload();
    return created;
  }
}

final campaignsControllerProvider =
    AsyncNotifierProvider<CampaignsController, List<CampaignSummary>>(
      CampaignsController.new,
      retry: (retryCount, error) => null,
    );

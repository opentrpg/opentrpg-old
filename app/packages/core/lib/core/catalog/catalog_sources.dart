import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../systems/system_registry.dart';
import 'catalog_models.dart';

class CatalogRevision extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

final catalogRevisionProvider = NotifierProvider<CatalogRevision, int>(CatalogRevision.new);

class CampaignCatalogRevision extends Notifier<int> {
  CampaignCatalogRevision(this.campaignId);

  final String campaignId;

  @override
  int build() => 0;

  void bump() => state++;
}

final campaignCatalogRevisionProvider =
    NotifierProvider.family<CampaignCatalogRevision, int, String>(CampaignCatalogRevision.new);

final catalogSourcesProvider = FutureProvider<List<CatalogSource>>((ref) {
  ref.watch(catalogRevisionProvider);
  return ref.watch(defaultGameSystemUiProvider).catalogSources(ref);
}, retry: (retryCount, error) => null);

final compendiumSourcesProvider = FutureProvider.autoDispose.family<List<CatalogSource>, String?>((
  ref,
  campaignId,
) {
  ref.watch(catalogRevisionProvider);
  if (campaignId == null) {
    return ref.watch(defaultGameSystemUiProvider).catalogSources(ref);
  }
  ref.watch(campaignCatalogRevisionProvider(campaignId));
  return ref
      .watch(campaignSystemUiProvider(campaignId))
      .catalogSources(ref, campaignId: campaignId);
}, retry: (retryCount, error) => null);

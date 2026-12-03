import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/catalog/catalog_sources.dart';
import '../../../core/network/api_error.dart';
import '../../../l10n/core_localizations.dart';
import '../../../l10n/device_locale.dart';
import '../domain/campaign_content_pack.dart';
import 'campaign_content_packs_repository.dart';

class CampaignContentPacksController extends AsyncNotifier<List<CampaignContentPack>> {
  CampaignContentPacksController(this.campaignId);

  final String campaignId;

  CampaignContentPacksRepository get _repository =>
      ref.read(campaignContentPacksRepositoryProvider);

  @override
  Future<List<CampaignContentPack>> build() {
    ref.watch(catalogRevisionProvider);
    return ref.watch(campaignContentPacksRepositoryProvider).list(campaignId);
  }

  Future<void> save(Set<String> packIds) async {
    final packs = await _repository.setEnabled(campaignId, packIds);
    state = AsyncData(packs);
    ref.read(campaignCatalogRevisionProvider(campaignId).notifier).bump();
  }
}

final campaignContentPacksControllerProvider = AsyncNotifierProvider.autoDispose
    .family<CampaignContentPacksController, List<CampaignContentPack>, String>(
      CampaignContentPacksController.new,
      retry: (retryCount, error) => null,
    );

String describeContentPacksError(Object error, {required String gm}) {
  final l = lookupCoreLocalizations(deviceLocale());
  if (error is DioException && error.response?.statusCode == 400) {
    final detail = problemDetail(error);
    return switch (problemCode(error)) {
      'missing-requirement' => detail ?? l.contentPacksErrorMissingRequirement,
      'unknown-pack' => detail ?? l.contentPacksErrorUnknownPack,
      _ => detail ?? l.contentPacksErrorInvalid,
    };
  }
  return describeApiError(
    error,
    byStatus: {403: l.contentPacksErrorForbidden(gm), 404: l.contentPacksErrorNotFound},
  );
}

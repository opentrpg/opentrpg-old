import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'beast_models.dart';
import 'catalog_filters.dart';
import 'catalog_repository.dart';
import 'models.dart';

typedef CreatureSearch = ({String? campaignId, String search});

typedef RuleSearch = ({String? campaignId, String search, String? category});

final creatureSearchProvider = FutureProvider.autoDispose
    .family<List<BeastSummary>, CreatureSearch>((ref, query) {
      watchCatalogScope(ref, query.campaignId);
      return ref
          .watch(catalogRepositoryProvider)
          .creatures(search: query.search, campaignId: query.campaignId);
    }, retry: catalogNoRetry);

final ruleSearchProvider = FutureProvider.autoDispose.family<List<RuleSummary>, RuleSearch>((
  ref,
  query,
) {
  watchCatalogScope(ref, query.campaignId);
  return ref
      .watch(catalogRepositoryProvider)
      .rules(search: query.search, category: query.category, campaignId: query.campaignId);
}, retry: catalogNoRetry);

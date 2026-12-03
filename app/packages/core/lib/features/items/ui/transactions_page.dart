import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/cache/stale_data.dart';
import '../../../core/network/api_error.dart';
import '../../../core/systems/system_registry.dart';
import '../../../core/ui/infinite_scroll_list.dart';
import '../../../core/ui/offline_widgets.dart';
import '../../../l10n/core_l10n.dart';
import '../../campaigns/data/campaigns_repository.dart';
import '../data/items_controllers.dart';
import 'item_feedback.dart';
import 'transaction_tile.dart';

class TransactionsPage extends ConsumerWidget {
  const TransactionsPage({super.key, required this.campaignId});

  final String campaignId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final transactions = ref.watch(transactionsControllerProvider(campaignId));
    return Scaffold(
      appBar: AppBar(title: Text(l.transactionsTitle)),
      body: OfflineBannerLayout(
        scopes: [staleTree('${CampaignsRepository.campaignPath(campaignId)}/transactions')],
        child: transactions.when(
          skipLoadingOnReload: true,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => ItemsErrorView(
            error: error,
            onRetry: () => ref.invalidate(transactionsControllerProvider(campaignId)),
          ),
          data: (page) => RefreshIndicator(
            onRefresh: () async => ref.invalidate(transactionsControllerProvider(campaignId)),
            child: page.items.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      const SizedBox(height: 96),
                      Center(
                        child: Text(l.transactionsEmpty, key: const Key('transactions-empty')),
                      ),
                    ],
                  )
                : InfiniteScrollList(
                    listKey: const Key('transactions-list'),
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: page.items.length,
                    hasMore: page.hasMore,
                    onLoadMore: () =>
                        ref.read(transactionsControllerProvider(campaignId).notifier).loadMore(),
                    describeError: describeItemError,
                    itemBuilder: (context, index) => TransactionTile(
                      system: ref.watch(campaignSystemUiProvider(campaignId)),
                      transaction: page.items[index],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

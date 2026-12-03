import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/catalog/catalog_models.dart' show Page;
import 'models.dart';
import 'shops_repository.dart';
import 'controller_common.dart';

class TransactionsController extends AsyncNotifier<Page<Transaction>> {
  TransactionsController(this.campaignId);

  final String campaignId;

  ShopsRepository get _repository => ref.read(shopsRepositoryProvider);

  @override
  Future<Page<Transaction>> build() =>
      _repository.transactions(campaignId, pageSize: itemsPageSize);

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || state.isLoading) return;
    final next = await _repository.transactions(
      campaignId,
      page: current.page + 1,
      pageSize: itemsPageSize,
    );
    if (!identical(state.value, current)) return;
    state = AsyncData(
      next.copyWith(items: [...current.items, ...next.items], page: current.page + 1),
    );
  }
}

final transactionsControllerProvider = AsyncNotifierProvider.autoDispose
    .family<TransactionsController, Page<Transaction>, String>(
      TransactionsController.new,
      retry: noRetry,
    );

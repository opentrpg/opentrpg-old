import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/catalog/catalog_models.dart' show Page;
import 'models.dart' show ItemSummary;

enum ItemSource {
  all('all'),
  catalog('catalog'),
  homebrew('homebrew');

  const ItemSource(this.apiValue);

  final String apiValue;
}

class CampaignItemsRepository {
  CampaignItemsRepository(this._client);

  final ApiClient _client;

  static const _api = '/api/v1/campaigns';

  Future<Page<ItemSummary>> list(
    String campaignId, {
    String? search,
    List<String> alsoIndexes = const [],
    String? category,
    String? subcategory,
    List<String>? indexes,
    Map<String, String> filters = const {},
    String? sort,
    ItemSource source = ItemSource.all,
    int page = 1,
    int pageSize = 30,
  }) async {
    final text = search?.trim();
    final result = await _client.getCached(
      '$_api/$campaignId/items',
      query: {
        if (text != null && text.isNotEmpty) 'search': text,
        if (text != null && text.isNotEmpty && alsoIndexes.isNotEmpty)
          'alsoIndexes': alsoIndexes.join(','),
        'category': category,
        'subcategory': subcategory,
        if (indexes != null && indexes.isNotEmpty) 'indexes': indexes.join(','),
        if (filters.isNotEmpty) 'filter': [for (final f in filters.entries) '${f.key}:${f.value}'],
        'sort': ?sort,
        'source': source.apiValue,
        'page': page,
        'pageSize': pageSize,
      },
      parse: (json) => Page.fromJson(json as Map<String, dynamic>, ItemSummary.fromJson),
    );
    return result.data;
  }

  Future<ItemSummary> create(String campaignId, Map<String, dynamic> template) async {
    final response = await _client.dio.post<Map<String, dynamic>>(
      '$_api/$campaignId/items',
      data: template,
    );
    return ItemSummary.fromJson(response.data!);
  }

  Future<ItemSummary> update(
    String campaignId,
    String templateId,
    Map<String, dynamic> template,
  ) async {
    final response = await _client.dio.patch<Map<String, dynamic>>(
      '$_api/$campaignId/items/$templateId',
      data: template,
    );
    return ItemSummary.fromJson(response.data!);
  }

  Future<void> delete(String campaignId, String templateId) async {
    await _client.dio.delete<void>('$_api/$campaignId/items/$templateId');
  }
}

final campaignItemsRepositoryProvider = Provider<CampaignItemsRepository>(
  (ref) => CampaignItemsRepository(ref.watch(apiClientProvider)),
);

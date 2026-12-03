import 'package:opentrpg_dnd5e/catalog/data/models.dart';
import 'package:opentrpg_core/features/items/data/campaign_items_repository.dart';

class FakeCampaignItemsRepository implements CampaignItemsRepository {
  FakeCampaignItemsRepository({this.srd = const [], List<ItemSummary> homebrew = const []})
    : homebrew = [...homebrew];

  final List<ItemSummary> srd;
  final List<ItemSummary> homebrew;
  Object? deleteError;
  final List<ItemSource> sources = [];
  final List<
    ({
      String? category,
      String? subcategory,
      List<String>? indexes,
      bool magic,
      String? rarity,
      String? sort,
    })
  >
  queries = [];
  final List<Map<String, dynamic>> created = [];
  final List<({String id, Map<String, dynamic> input})> updated = [];
  final List<String> deleted = [];

  @override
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
    sources.add(source);
    final magic = filters['magic'] == 'true';
    final rarity = filters['rarity'];
    queries.add((
      category: category,
      subcategory: subcategory,
      indexes: indexes,
      magic: magic,
      rarity: rarity,
      sort: sort,
    ));
    final q = (search ?? '').toLowerCase();
    final categories = category?.split(',');
    final all =
        [if (source != ItemSource.homebrew) ...srd, if (source != ItemSource.catalog) ...homebrew]
            .where((i) => i.name.toLowerCase().contains(q) || alsoIndexes.contains(i.index))
            .where((i) => categories == null || categories.contains(i.category))
            .where(
              (i) =>
                  subcategory == null ||
                  (i.subcategory ?? '').toLowerCase().startsWith(subcategory.toLowerCase()),
            )
            .where((i) => indexes == null || indexes.contains(i.index))
            .where((i) => !magic || i.rarity != null)
            .where((i) => rarity == null || i.rarity == rarity)
            .toList();
    if (sort == 'price') {
      all.sort((a, b) => (a.cost ?? 1 << 40).compareTo(b.cost ?? 1 << 40));
    }
    return Page(items: all, total: all.length, page: page, pageSize: pageSize);
  }

  @override
  Future<ItemSummary> create(String campaignId, Map<String, dynamic> input) async {
    created.add(input);
    final id = 'hb${created.length}';
    homebrew.add(
      ItemSummary(id: id, name: input['name'] as String, category: input['category'] as String),
    );
    return ItemDetail(id: id, name: input['name'] as String, category: input['category'] as String);
  }

  @override
  Future<ItemSummary> update(
    String campaignId,
    String templateId,
    Map<String, dynamic> input,
  ) async {
    updated.add((id: templateId, input: input));
    final index = homebrew.indexWhere((i) => i.id == templateId);
    homebrew[index] = ItemSummary(
      id: templateId,
      name: input['name'] as String,
      category: input['category'] as String,
    );
    return ItemDetail(
      id: templateId,
      name: input['name'] as String,
      category: input['category'] as String,
    );
  }

  @override
  Future<void> delete(String campaignId, String templateId) async {
    if (deleteError != null) throw deleteError!;
    deleted.add(templateId);
    homebrew.removeWhere((i) => i.id == templateId);
  }
}

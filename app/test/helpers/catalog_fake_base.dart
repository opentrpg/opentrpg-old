import 'package:opentrpg_dnd5e/catalog/data/models.dart';

mixin CatalogFakeBase {
  Map<String, Set<String>> get enabledPacks;

  final List<String?> campaignCalls = [];
  Object? error;

  bool visible(String? source, String? campaignId) {
    final enabled = campaignId == null ? null : enabledPacks[campaignId];
    if (enabled == null || source == null || source == 'srd' || source == 'homebrew') return true;
    return enabled.contains(source);
  }

  List<T> scoped<T>(List<T> all, String? Function(T) sourceOf, String? campaignId) {
    campaignCalls.add(campaignId);
    return [
      for (final e in all)
        if (visible(sourceOf(e), campaignId)) e,
    ];
  }

  void fail() {
    if (error != null) throw error!;
  }

  Page<T> slice<T>(List<T> all, int page, int pageSize) {
    final start = (page - 1) * pageSize;
    final items = start >= all.length ? <T>[] : all.skip(start).take(pageSize).toList();
    return Page(items: items, total: all.length, page: page, pageSize: pageSize);
  }
}

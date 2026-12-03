import 'lore_category.dart';
import 'lore_entry.dart';

Map<LoreCategory, List<LoreSummary>> groupLore(List<LoreSummary> entries, String query) {
  final q = query.trim().toLowerCase();
  final grouped = <LoreCategory, List<LoreSummary>>{};
  for (final category in LoreCategory.values) {
    final inCategory =
        entries
            .where(
              (e) =>
                  e.category == category &&
                  (q.isEmpty ||
                      e.title.toLowerCase().contains(q) ||
                      e.slug.toLowerCase().contains(q)),
            )
            .toList()
          ..sort((a, b) {
            final byOrder = a.sortOrder.compareTo(b.sortOrder);
            return byOrder != 0 ? byOrder : a.title.toLowerCase().compareTo(b.title.toLowerCase());
          });
    if (inCategory.isNotEmpty) grouped[category] = inCategory;
  }
  return grouped;
}

Set<String> descendantsOf(String id, List<LoreSummary> entries) {
  final result = <String>{id};
  var added = true;
  while (added) {
    added = false;
    for (final e in entries) {
      if (e.parentId != null && result.contains(e.parentId) && result.add(e.id)) added = true;
    }
  }
  return result;
}

import 'package:opentrpg_core/core/content/content_visibility.dart';
import 'package:opentrpg_core/features/lore/data/lore_repository.dart';
import 'package:opentrpg_core/features/lore/data/models.dart';

import 'fakes.dart';

LoreSummary makeLore({
  String id = 'l1',
  String title = 'Valle del Norte',
  String? slug,
  LoreCategory category = LoreCategory.region,
  ContentVisibility visibility = ContentVisibility.players,
  String? parentId,
  String? coverFileId,
}) => LoreSummary(
  id: id,
  campaignId: 'c1',
  title: title,
  slug: slug ?? title.toLowerCase().replaceAll(' ', '-'),
  category: category,
  visibility: visibility,
  parentId: parentId,
  coverFileId: coverFileId,
);

class FakeLoreRepository implements LoreRepository {
  FakeLoreRepository({
    List<LoreSummary> entries = const [],
    Map<String, String> content = const {},
    this.isDm = false,
  }) : entries = [...entries],
       content = {...content};

  final List<LoreSummary> entries;
  final Map<String, String> content;
  final bool isDm;
  Object? error;
  final List<LoreDraft> created = [];
  final List<String> deleted = [];

  @override
  Future<List<LoreSummary>> list(String campaignId) async {
    if (error != null) throw error!;
    return [
      for (final e in entries)
        if (isDm || e.visibility == ContentVisibility.players) e,
    ];
  }

  LoreEntry _entry(String id) {
    final e = entries.firstWhere((e) => e.id == id, orElse: () => throw dioError(404));
    if (!isDm && e.visibility.isDmOnly) throw dioError(404);
    return LoreEntry(
      id: e.id,
      campaignId: e.campaignId,
      title: e.title,
      slug: e.slug,
      category: e.category,
      visibility: e.visibility,
      parentId: e.parentId,
      coverFileId: e.coverFileId,
      contentMarkdown: content[id] ?? '',
    );
  }

  @override
  Future<LoreEntry> get(String id) async {
    if (error != null) throw error!;
    return _entry(id);
  }

  @override
  Future<LoreEntry> create(String campaignId, LoreDraft draft) async {
    created.add(draft);
    final id = 'new${created.length}';
    entries.add(
      LoreSummary(
        id: id,
        campaignId: campaignId,
        title: draft.title,
        slug: draft.title.toLowerCase().replaceAll(' ', '-'),
        category: draft.category,
        visibility: draft.visibility,
        parentId: draft.parentId,
      ),
    );
    content[id] = draft.contentMarkdown;
    return _entry(id);
  }

  @override
  Future<LoreEntry> update(String id, LoreDraft draft) => throw UnimplementedError();

  @override
  Future<void> delete(String id) async {
    deleted.add(id);
    entries.removeWhere((e) => e.id == id);
  }

  @override
  Future<LoreAttachment> addAttachment(String id, {required String fileId, String? caption}) =>
      throw UnimplementedError();

  @override
  Future<void> removeAttachment(String id, String attachmentId) => throw UnimplementedError();
}

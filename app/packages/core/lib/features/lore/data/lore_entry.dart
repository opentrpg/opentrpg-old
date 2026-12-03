import '../../../core/content/content_visibility.dart';
import '../../../core/files/stored_file.dart';
import 'lore_attachment.dart';
import 'lore_category.dart';
import 'lore_json.dart';

class LoreSummary {
  const LoreSummary({
    required this.id,
    required this.campaignId,
    required this.title,
    required this.slug,
    required this.category,
    required this.visibility,
    this.parentId,
    this.sortOrder = 0,
    this.coverFileId,
    this.coverUrl,
    this.updatedAt,
  });

  factory LoreSummary.fromJson(Map<String, dynamic> json) => LoreSummary(
    id: json['id'] as String,
    campaignId: json['campaignId'] as String? ?? '',
    title: json['title'] as String? ?? '',
    slug: json['slug'] as String? ?? '',
    category: LoreCategory.fromApi(json['category']),
    visibility: ContentVisibility.fromApi(json['visibility']),
    parentId: textOrNull(json['parentId']),
    sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
    coverFileId: textOrNull(json['coverFileId']),
    coverUrl: textOrNull(json['coverUrl']),
    updatedAt: parseDate(json['updatedAt']),
  );

  final String id;
  final String campaignId;
  final String title;
  final String slug;
  final LoreCategory category;
  final ContentVisibility visibility;
  final String? parentId;
  final int sortOrder;
  final String? coverFileId;
  final String? coverUrl;
  final DateTime? updatedAt;

  String? get cover => coverUrl ?? (coverFileId == null ? null : filePath(coverFileId!));
}

class LoreEntry extends LoreSummary {
  const LoreEntry({
    required super.id,
    required super.campaignId,
    required super.title,
    required super.slug,
    required super.category,
    required super.visibility,
    super.parentId,
    super.sortOrder,
    super.coverFileId,
    super.coverUrl,
    super.updatedAt,
    this.contentMarkdown = '',
    this.attachments = const [],
  });

  factory LoreEntry.fromJson(Map<String, dynamic> json) {
    final summary = LoreSummary.fromJson(json);
    return LoreEntry(
      id: summary.id,
      campaignId: summary.campaignId,
      title: summary.title,
      slug: summary.slug,
      category: summary.category,
      visibility: summary.visibility,
      parentId: summary.parentId,
      sortOrder: summary.sortOrder,
      coverFileId: summary.coverFileId,
      coverUrl: summary.coverUrl,
      updatedAt: summary.updatedAt,
      contentMarkdown: json['contentMarkdown'] as String? ?? '',
      attachments: parseObjects(json['attachments'], LoreAttachment.fromJson),
    );
  }

  final String contentMarkdown;
  final List<LoreAttachment> attachments;
}

class LoreDraft {
  const LoreDraft({
    required this.title,
    required this.category,
    required this.visibility,
    this.contentMarkdown = '',
    this.parentId,
    this.coverFileId,
  });

  final String title;
  final LoreCategory category;
  final ContentVisibility visibility;
  final String contentMarkdown;
  final String? parentId;
  final String? coverFileId;

  Map<String, dynamic> toJson() => {
    'title': title,
    'category': category.apiValue,
    'contentMarkdown': contentMarkdown,
    'visibility': visibility.apiValue,
    'parentId': parentId,
    'coverFileId': coverFileId,
  };
}

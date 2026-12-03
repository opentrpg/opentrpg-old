import '../../../core/files/stored_file.dart';
import '../../../l10n/core_l10n.dart';

enum LibraryCategory {
  rules('Rules'),
  adventure('Adventure'),
  supplement('Supplement'),
  homebrew('Homebrew'),
  other('Other');

  const LibraryCategory(this.apiValue);

  final String apiValue;

  String labelIn(CoreLocalizations l10n) => switch (this) {
    rules => l10n.libraryCategoryRules,
    adventure => l10n.libraryCategoryAdventure,
    supplement => l10n.libraryCategorySupplement,
    homebrew => l10n.libraryCategoryHomebrew,
    other => l10n.libraryCategoryOther,
  };

  static LibraryCategory fromApi(Object? value) => LibraryCategory.values.firstWhere(
    (c) => c.apiValue.toLowerCase() == value.toString().toLowerCase(),
    orElse: () => LibraryCategory.other,
  );
}

String? _strOrNull(Object? value) {
  final text = value?.toString() ?? '';
  return text.isEmpty ? null : text;
}

class LibraryDocument {
  const LibraryDocument({
    required this.id,
    required this.title,
    required this.category,
    required this.fileId,
    required this.url,
    this.description,
    this.fileName = '',
    this.sizeBytes = 0,
    this.pageCount,
    this.isSystem = false,
    this.note,
  });

  factory LibraryDocument.fromJson(Map<String, dynamic> json) {
    final fileId = json['fileId'] as String? ?? '';
    return LibraryDocument(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      description: _strOrNull(json['description']),
      category: LibraryCategory.fromApi(json['category']),
      fileId: fileId,
      url: _strOrNull(json['url']) ?? filePath(fileId),
      fileName: json['fileName'] as String? ?? '',
      sizeBytes: (json['sizeBytes'] as num?)?.toInt() ?? 0,
      pageCount: (json['pageCount'] as num?)?.toInt(),
      isSystem: json['isSystem'] as bool? ?? false,
      note: _strOrNull(json['note']),
    );
  }

  final String id;
  final String title;
  final String? description;
  final LibraryCategory category;
  final String fileId;

  final String url;
  final String fileName;
  final int sizeBytes;
  final int? pageCount;

  final bool isSystem;

  final String? note;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'category': category.apiValue,
    'fileId': fileId,
    'url': url,
    'fileName': fileName,
    'sizeBytes': sizeBytes,
    'pageCount': pageCount,
    'isSystem': isSystem,
    'note': note,
  };
}

List<LibraryDocument> filterLibrary(
  List<LibraryDocument> documents, {
  String query = '',
  LibraryCategory? category,
}) {
  final q = query.trim().toLowerCase();
  return [
    for (final d in documents)
      if ((category == null || d.category == category) &&
          (q.isEmpty ||
              d.title.toLowerCase().contains(q) ||
              (d.description ?? '').toLowerCase().contains(q)))
        d,
  ];
}

enum DownloadStatus { idle, downloading, available }

class DocumentDownload {
  const DocumentDownload(this.status, [this.progress]);

  static const idle = DocumentDownload(DownloadStatus.idle);
  static const available = DocumentDownload(DownloadStatus.available);

  final DownloadStatus status;

  final double? progress;
}

String libraryPageKey(String documentId) => 'library.$documentId.page';

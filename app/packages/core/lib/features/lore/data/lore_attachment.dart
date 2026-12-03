import 'lore_json.dart';

class LoreAttachment {
  const LoreAttachment({
    required this.id,
    required this.fileId,
    required this.fileName,
    required this.contentType,
    required this.url,
    this.caption,
  });

  factory LoreAttachment.fromJson(Map<String, dynamic> json) => LoreAttachment(
    id: json['id'] as String,
    fileId: json['fileId'] as String? ?? '',
    fileName: json['fileName'] as String? ?? '',
    contentType: json['contentType'] as String? ?? '',
    url: json['url'] as String? ?? '',
    caption: textOrNull(json['caption']),
  );

  final String id;
  final String fileId;
  final String fileName;
  final String contentType;
  final String url;
  final String? caption;

  bool get isImage => contentType.startsWith('image/');
}

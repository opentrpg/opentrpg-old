/// A version published as a GitHub release of the project, with the file for
/// this platform (APK on Android, AppImage on Linux) when it has one.
class AppRelease {
  const AppRelease({
    required this.version,
    required this.notes,
    required this.pageUrl,
    this.downloadUrl,
    this.sizeBytes = 0,
    this.publishedAt,
  });

  /// Reads one entry of `GET /repos/{owner}/{repo}/releases`; the asset whose
  /// name ends with [assetSuffix] is the download, if there is one.
  factory AppRelease.fromGitHub(Map<String, dynamic> json, {String? assetSuffix}) {
    final assets = (json['assets'] as List? ?? const []).whereType<Map>();
    final asset = assetSuffix == null
        ? null
        : assets.where((a) => '${a['name']}'.endsWith(assetSuffix)).firstOrNull;
    final tag = json['tag_name'] as String;
    return AppRelease(
      version: tag.startsWith('v') ? tag.substring(1) : tag,
      notes: json['body'] as String? ?? '',
      pageUrl: json['html_url'] as String,
      downloadUrl: asset?['browser_download_url'] as String?,
      sizeBytes: (asset?['size'] as num?)?.toInt() ?? 0,
      publishedAt: DateTime.tryParse(json['published_at'] as String? ?? ''),
    );
  }

  /// Semantic version shown to the user ("1.2.0"), without the tag's "v".
  final String version;
  final String notes;

  /// The release page on GitHub, opened when there is no file for this platform.
  final String pageUrl;

  /// The file for this platform, or null.
  final String? downloadUrl;
  final int sizeBytes;
  final DateTime? publishedAt;
}

/// "12,3 MB" (or KB for small files).
String formatReleaseSize(int bytes) {
  if (bytes <= 0) return '';
  const mb = 1024 * 1024;
  if (bytes < mb) return '${(bytes / 1024).ceil()} KB';
  return '${(bytes / mb).toStringAsFixed(1).replaceAll('.', ',')} MB';
}

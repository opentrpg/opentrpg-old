import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_release.dart';
import 'version_compare.dart';

/// The public GitHub repository whose releases carry the APK and the AppImage.
const releasesRepository = 'opentrpg/opentrpg';

/// The ending of the file for this platform in a release, or null when the
/// releases bring none (the release page is opened instead).
final releaseAssetSuffixProvider = Provider<String?>(
  (ref) => switch (defaultTargetPlatform) {
    TargetPlatform.android => '.apk',
    TargetPlatform.linux => '.AppImage',
    _ => null,
  },
);

/// Reads the releases of [releasesRepository] (anonymous, the GitHub API).
class GitHubReleasesRepository {
  GitHubReleasesRepository(this._dio, {this.assetSuffix});

  final Dio _dio;
  final String? assetSuffix;

  /// The newest published release (drafts left out), or null when there is none.
  Future<AppRelease?> latest() async {
    final response = await _dio.get<List<dynamic>>(
      'https://api.github.com/repos/$releasesRepository/releases',
      queryParameters: {'per_page': 20},
      options: Options(headers: {'Accept': 'application/vnd.github+json'}),
    );
    final releases = (response.data ?? const [])
        .whereType<Map>()
        .map(Map<String, dynamic>.from)
        .where((json) => json['draft'] != true && json['tag_name'] is String)
        .map((json) => AppRelease.fromGitHub(json, assetSuffix: assetSuffix))
        .toList();
    if (releases.isEmpty) return null;
    return releases.reduce((a, b) => compareVersions(a.version, b.version) >= 0 ? a : b);
  }
}

final githubReleasesRepositoryProvider = Provider<GitHubReleasesRepository>(
  (ref) => GitHubReleasesRepository(
    Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
      ),
    ),
    assetSuffix: ref.watch(releaseAssetSuffixProvider),
  ),
);

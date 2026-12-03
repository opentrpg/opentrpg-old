import 'package:flutter/foundation.dart';

@immutable
class ServerConfig {
  ServerConfig({
    this.baseUrl = '',
    List<String> recentUrls = const [],
    Map<String, String> trustedFingerprints = const {},
  }) : recentUrls = List.unmodifiable(_limitRecents(recentUrls)),
       trustedFingerprints = Map.unmodifiable(trustedFingerprints);

  static const maxRecentUrls = 5;

  final String baseUrl;

  final List<String> recentUrls;

  final Map<String, String> trustedFingerprints;

  bool get isConfigured => baseUrl.isNotEmpty;

  ServerConfig copyWith({
    String? baseUrl,
    List<String>? recentUrls,
    Map<String, String>? trustedFingerprints,
  }) => ServerConfig(
    baseUrl: baseUrl ?? this.baseUrl,
    recentUrls: recentUrls ?? this.recentUrls,
    trustedFingerprints: trustedFingerprints ?? this.trustedFingerprints,
  );

  ServerConfig withRecent(String url) => copyWith(recentUrls: [url, ...recentUrls]);

  ServerConfig withoutRecent(String url) =>
      copyWith(recentUrls: recentUrls.where((u) => u != url).toList());

  static List<String> _limitRecents(List<String> urls) {
    final seen = <String>{};
    return [
      for (final url in urls)
        if (url.isNotEmpty && seen.add(url)) url,
    ].take(maxRecentUrls).toList();
  }

  @override
  bool operator ==(Object other) =>
      other is ServerConfig &&
      other.baseUrl == baseUrl &&
      listEquals(other.recentUrls, recentUrls) &&
      mapEquals(other.trustedFingerprints, trustedFingerprints);

  @override
  int get hashCode => Object.hash(
    baseUrl,
    Object.hashAll(recentUrls),
    Object.hashAll(trustedFingerprints.entries.map((e) => Object.hash(e.key, e.value))),
  );
}

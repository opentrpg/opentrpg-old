import '../../../l10n/core_l10n.dart';
import '../../../l10n/device_locale.dart';

class ContentPack {
  const ContentPack({
    required this.id,
    required this.name,
    required this.version,
    this.systemId = '',
    this.formatVersion = 0,
    this.isBase = false,
    this.requires = const [],
    this.importedAt,
    this.counts = const {},
  });

  factory ContentPack.fromJson(Map<String, dynamic> json) => ContentPack(
    id: json['id'] as String? ?? '',
    name: json['name'] as String? ?? json['id'] as String? ?? '',
    version: json['version'] as String? ?? '',
    systemId: json['systemId'] as String? ?? '',
    formatVersion: (json['formatVersion'] as num?)?.toInt() ?? 0,
    isBase: json['isBase'] as bool? ?? false,
    requires: parseContentPackIds(json['requires']),
    importedAt: DateTime.tryParse(json['importedAt'] as String? ?? ''),
    counts: parseContentPackCounts(json['counts']),
  );

  final String id;
  final String name;
  final String version;

  final String systemId;

  final int formatVersion;

  final bool isBase;

  final List<String> requires;
  final DateTime? importedAt;

  final Map<String, int> counts;

  String get countsSummary => contentPackCountsSummary(counts);
}

List<String> parseContentPackIds(Object? json) => json is List
    ? [
        for (final e in json)
          if (e is String && e.isNotEmpty) e,
      ]
    : const [];

Map<String, int> parseContentPackCounts(Object? json) => json is Map
    ? {
        for (final entry in json.entries)
          if (entry.value is num) entry.key.toString(): (entry.value as num).toInt(),
      }
    : const {};

String contentPackCountsSummary(Map<String, int> counts, [CoreLocalizations? l10n]) {
  final strings = l10n ?? lookupCoreLocalizations(deviceLocale());
  final labels = <String, String Function(int)>{
    'classes': strings.contentPackCountClasses,
    'subclasses': strings.contentPackCountSubclasses,
    'features': strings.contentPackCountFeatures,
    'items': strings.contentPackCountItems,
    'spells': strings.contentPackCountSpells,
    'races': strings.contentPackCountRaces,
    'subraces': strings.contentPackCountSubraces,
    'raceExtensions': strings.contentPackCountRaceExtensions,
    'traits': strings.contentPackCountTraits,
    'backgrounds': strings.contentPackCountBackgrounds,
    'feats': strings.contentPackCountFeats,
    'creatures': strings.contentPackCountCreatures,
    'conditions': strings.contentPackCountConditions,
    'rules': strings.contentPackCountRules,
    'reference': strings.contentPackCountReference,
    'trinkets': strings.contentPackCountTrinkets,
  };
  return [
    for (final entry in labels.entries)
      if ((counts[entry.key] ?? 0) > 0) entry.value(counts[entry.key]!),
  ].join(' · ');
}

class ContentPackImportResult {
  const ContentPackImportResult({
    required this.id,
    required this.name,
    required this.version,
    this.counts = const {},
  });

  factory ContentPackImportResult.fromJson(Map<String, dynamic> json) => ContentPackImportResult(
    id: json['id'] as String? ?? '',
    name: json['name'] as String? ?? json['id'] as String? ?? '',
    version: json['version'] as String? ?? '',
    counts: parseContentPackCounts(json['counts']),
  );

  final String id;
  final String name;
  final String version;
  final Map<String, int> counts;

  String get countsSummary => contentPackCountsSummary(counts);
}

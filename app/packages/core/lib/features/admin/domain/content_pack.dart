import '../../../core/systems/game_system_ui.dart';
import '../../../l10n/core_l10n.dart';
import '../../../l10n/device_locale.dart';
import '../../content_packs/domain/pack_translation.dart';

export '../../content_packs/domain/pack_translation.dart';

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
    this.edition,
    this.releasedOn,
    this.kind = ContentPackKind.content,
    this.language,
    this.translates = const [],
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
    edition: json['edition'] is String && (json['edition'] as String).isNotEmpty
        ? json['edition'] as String
        : null,
    releasedOn: DateTime.tryParse(json['releasedOn'] as String? ?? ''),
    kind: ContentPackKind.fromApi(json['kind']),
    language: packLanguageOf(json['language']),
    translates: parseContentPackIds(json['translates']),
  );

  final String id;
  final String name;
  final String version;

  final String systemId;

  final String? edition;

  final DateTime? releasedOn;

  final int formatVersion;

  final bool isBase;

  final List<String> requires;
  final DateTime? importedAt;

  final Map<String, int> counts;

  final ContentPackKind kind;
  final String? language;
  final List<String> translates;

  bool get isTranslation => kind == ContentPackKind.translation;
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

String contentPackCountsSummary(
  Map<String, int> counts,
  GameSystemUi system, [
  CoreLocalizations? l10n,
]) {
  final strings = l10n ?? lookupCoreLocalizations(deviceLocale());
  final generic = <String, String Function(int)>{
    'items': strings.contentPackCountItems,
    'creatures': strings.contentPackCountCreatures,
    'rules': strings.contentPackCountRules,
    'reference': strings.contentPackCountReference,
  };
  final order = [
    ...system.contentTypeOrder,
    for (final type in generic.keys)
      if (!system.contentTypeOrder.contains(type)) type,
  ];
  return [
    for (final type in order)
      if ((counts[type] ?? 0) > 0)
        generic[type]?.call(counts[type]!) ?? system.contentTypeLabel(type, counts[type]!),
  ].where((label) => label.isNotEmpty).join(' · ');
}

class ContentPackImportResult {
  const ContentPackImportResult({
    required this.id,
    required this.name,
    required this.version,
    this.counts = const {},
    this.kind = ContentPackKind.content,
    this.language,
    this.translates = const [],
  });

  factory ContentPackImportResult.fromJson(Map<String, dynamic> json) => ContentPackImportResult(
    id: json['id'] as String? ?? '',
    name: json['name'] as String? ?? json['id'] as String? ?? '',
    version: json['version'] as String? ?? '',
    counts: parseContentPackCounts(json['counts']),
    kind: ContentPackKind.fromApi(json['kind']),
    language: packLanguageOf(json['language']),
    translates: parseContentPackIds(json['translates']),
  );

  final String id;
  final String name;
  final String version;
  final Map<String, int> counts;
  final ContentPackKind kind;
  final String? language;
  final List<String> translates;
}

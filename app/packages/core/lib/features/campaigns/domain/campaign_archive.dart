/// A content pack the archive names and whether this server has it.
enum ArchivePackState {
  ok,

  /// This server does not have it: what depends on it must be replaced.
  missing,

  /// This server has another version.
  version;

  static ArchivePackState fromApi(Object? value) => switch (value) {
    'missing' => missing,
    'version' => version,
    _ => ok,
  };
}

class ArchivePackStatus {
  const ArchivePackStatus({
    required this.id,
    required this.name,
    required this.version,
    required this.state,
    this.installedVersion,
  });

  factory ArchivePackStatus.fromJson(Map<String, dynamic> json) => ArchivePackStatus(
    id: json['id'] as String? ?? '',
    name: json['name'] as String? ?? '',
    version: json['version'] as String? ?? '',
    state: ArchivePackState.fromApi(json['status']),
    installedVersion: json['installedVersion'] as String?,
  );

  final String id;
  final String name;
  final String version;
  final ArchivePackState state;
  final String? installedVersion;
}

Map<String, int> _counts(Object? json) => {
  if (json is Map)
    for (final entry in json.entries)
      if (entry.value is num) '${entry.key}': (entry.value as num).toInt(),
};

List<String> _strings(Object? json) => [
  for (final item in json as List<dynamic>? ?? const [])
    if (item is String) item,
];

/// Preview of a campaign archive (`POST /campaigns/import?dryRun=true`).
class CampaignArchivePreview {
  const CampaignArchivePreview({
    required this.name,
    required this.systemId,
    required this.systemName,
    required this.counts,
    required this.contentPacks,
    required this.missingPacks,
    required this.unassignedCharacters,
    required this.sizeBytes,
    required this.warnings,
    this.serverVersion,
    this.exportedAt,
  });

  factory CampaignArchivePreview.fromJson(Map<String, dynamic> json) => CampaignArchivePreview(
    name: json['name'] as String? ?? '',
    systemId: json['systemId'] as String? ?? '',
    systemName: json['systemName'] as String? ?? '',
    serverVersion: json['serverVersion'] as String?,
    exportedAt: DateTime.tryParse(json['exportedAt'] as String? ?? ''),
    counts: _counts(json['counts']),
    contentPacks: [
      for (final item in json['contentPacks'] as List<dynamic>? ?? const [])
        if (item is Map) ArchivePackStatus.fromJson(Map<String, dynamic>.from(item)),
    ],
    missingPacks: json['missingPacks'] as bool? ?? false,
    unassignedCharacters: (json['unassignedCharacters'] as num?)?.toInt() ?? 0,
    sizeBytes: (json['sizeBytes'] as num?)?.toInt() ?? 0,
    warnings: _strings(json['warnings']),
  );

  final String name;
  final String systemId;
  final String systemName;
  final String? serverVersion;
  final DateTime? exportedAt;

  /// Rows per kind of data (`characters`, `maps`, `files`…).
  final Map<String, int> counts;
  final List<ArchivePackStatus> contentPacks;

  /// Some pack is missing in this server: importing needs an explicit confirmation.
  final bool missingPacks;
  final int unassignedCharacters;
  final int sizeBytes;
  final List<String> warnings;
}

/// The campaign an import created.
class CampaignArchiveImportResult {
  const CampaignArchiveImportResult({
    required this.campaignId,
    required this.name,
    required this.unassignedCharacters,
    required this.warnings,
  });

  factory CampaignArchiveImportResult.fromJson(Map<String, dynamic> json) =>
      CampaignArchiveImportResult(
        campaignId: json['campaignId'] as String? ?? '',
        name: json['name'] as String? ?? '',
        unassignedCharacters: (json['unassignedCharacters'] as num?)?.toInt() ?? 0,
        warnings: _strings(json['warnings']),
      );

  final String campaignId;
  final String name;
  final int unassignedCharacters;
  final List<String> warnings;
}

/// Spanish labels of the counts of an archive, in the order they are shown.
const archiveCountLabels = <String, String>{
  'characters': 'Personajes',
  'characterItems': 'Objetos de personajes',
  'itemTemplates': 'Objetos propios',
  'shops': 'Tiendas',
  'stashItems': 'Objetos del alijo',
  'transactions': 'Transacciones',
  'lore': 'Entradas de lore',
  'maps': 'Mapas',
  'mapPins': 'Puntos de mapa',
  'sessions': 'Sesiones',
  'messages': 'Mensajes secretos',
  'campaignDocuments': 'Documentos recomendados',
  'files': 'Ficheros',
};

/// "12,3 MB", "850 KB".
String formatArchiveSize(int bytes) {
  if (bytes >= 1024 * 1024) {
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1).replaceAll('.', ',')} MB';
  }
  return '${(bytes / 1024).ceil()} KB';
}

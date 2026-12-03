import '../../admin/domain/content_pack.dart' show parseContentPackIds;

class CampaignContentPack {
  const CampaignContentPack({
    required this.id,
    required this.name,
    this.version = '',
    this.isBase = false,
    this.enabled = false,
    this.requires = const [],
  });

  factory CampaignContentPack.fromJson(Map<String, dynamic> json) => CampaignContentPack(
    id: json['id'] as String? ?? '',
    name: json['name'] as String? ?? json['id'] as String? ?? '',
    version: json['version'] as String? ?? '',
    isBase: json['isBase'] as bool? ?? false,
    enabled: (json['enabled'] as bool? ?? false) || (json['isBase'] as bool? ?? false),
    requires: parseContentPackIds(json['requires']),
  );

  final String id;
  final String name;
  final String version;

  final bool isBase;
  final bool enabled;

  final List<String> requires;
}

Map<String, List<String>> missingPackRequirements(
  List<CampaignContentPack> packs,
  Set<String> enabled,
) {
  final base = {
    for (final p in packs)
      if (p.isBase) p.id,
  };
  return {
    for (final pack in packs)
      if (!pack.isBase && enabled.contains(pack.id))
        if (pack.requires.where((r) => !enabled.contains(r) && !base.contains(r)).toList()
            case final missing when missing.isNotEmpty)
          pack.id: missing,
  };
}

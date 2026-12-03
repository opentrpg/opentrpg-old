import 'content_pack.dart'
    show ContentPackKind, packLanguageOf, parseContentPackCounts, parseContentPackIds;

class ContentPackElement {
  const ContentPackElement({required this.type, required this.index, required this.name});

  factory ContentPackElement.fromJson(Map<String, dynamic> json) => ContentPackElement(
    type: _text(json['type']),
    index: _text(json['index']),
    name: _text(json['name'] ?? json['index']),
  );

  final String type;
  final String index;
  final String name;
}

class ContentPackRename {
  const ContentPackRename({required this.type, required this.from, required this.to});

  factory ContentPackRename.fromJson(Map<String, dynamic> json) => ContentPackRename(
    type: _text(json['type']),
    from: _text(json['from']),
    to: _text(json['to']),
  );

  final String type;
  final String from;
  final String to;
}

class ContentPackUse {
  const ContentPackUse({
    required this.type,
    required this.index,
    required this.change,
    required this.name,
  });

  factory ContentPackUse.fromJson(Map<String, dynamic> json) => ContentPackUse(
    type: _text(json['type']),
    index: _text(json['index']),
    change: _text(json['change']),
    name: _text(json['name']),
  );

  final String type;
  final String index;
  final String change;
  final String name;
}

class AffectedCharacter {
  const AffectedCharacter({
    required this.id,
    required this.name,
    this.owner,
    this.uses = const [],
  });

  factory AffectedCharacter.fromJson(Map<String, dynamic> json) => AffectedCharacter(
    id: _text(json['id']),
    name: _text(json['name']),
    owner: json['owner'] is String ? json['owner'] as String : null,
    uses: _list(json['uses'], ContentPackUse.fromJson),
  );

  final String id;
  final String name;
  final String? owner;
  final List<ContentPackUse> uses;
}

class AffectedCampaign {
  const AffectedCampaign({required this.id, required this.name, this.characters = const []});

  factory AffectedCampaign.fromJson(Map<String, dynamic> json) => AffectedCampaign(
    id: _text(json['id']),
    name: _text(json['name']),
    characters: _list(json['characters'], AffectedCharacter.fromJson),
  );

  final String id;
  final String name;
  final List<AffectedCharacter> characters;
}

class ContentPackReport {
  const ContentPackReport({
    required this.packId,
    required this.name,
    required this.version,
    this.previousVersion,
    this.added = const [],
    this.changed = const [],
    this.removed = const [],
    this.renamed = const [],
    this.campaigns = const [],
    this.kind = ContentPackKind.content,
    this.language,
    this.translates = const [],
    this.translated,
    this.translationsWithoutTarget = const [],
  });

  factory ContentPackReport.fromJson(Map<String, dynamic> json) {
    final affected = json['affected'];
    final previous = json['previousVersion'];
    return ContentPackReport(
      packId: _text(json['packId']),
      name: _text(json['name']),
      version: _text(json['version']),
      previousVersion: previous is String ? previous : null,
      added: _list(json['added'], ContentPackElement.fromJson),
      changed: _list(json['changed'], ContentPackElement.fromJson),
      removed: _list(json['removed'], ContentPackElement.fromJson),
      renamed: _list(json['renamed'], ContentPackRename.fromJson),
      campaigns: _list(affected is Map ? affected['campaigns'] : null, AffectedCampaign.fromJson),
      kind: ContentPackKind.fromApi(json['kind']),
      language: packLanguageOf(json['language']),
      translates: parseContentPackIds(json['translates']),
      translated: json['translated'] is Map ? parseContentPackCounts(json['translated']) : null,
      translationsWithoutTarget: _list(
        json['translationsWithoutTarget'],
        ContentPackElement.fromJson,
      ),
    );
  }

  final String packId;
  final String name;
  final String version;
  final String? previousVersion;
  final List<ContentPackElement> added;
  final List<ContentPackElement> changed;
  final List<ContentPackElement> removed;
  final List<ContentPackRename> renamed;
  final List<AffectedCampaign> campaigns;
  final ContentPackKind kind;
  final String? language;
  final List<String> translates;
  final Map<String, int>? translated;
  final List<ContentPackElement> translationsWithoutTarget;

  bool get isTranslation => kind == ContentPackKind.translation;

  bool get needsReview => replacesInstalled || isTranslation;

  bool get replacesInstalled => previousVersion != null;

  int get affectedCharacters => campaigns.fold(0, (sum, c) => sum + c.characters.length);
}

String _text(Object? value) => value is String ? value : (value?.toString() ?? '');

List<T> _list<T>(Object? json, T Function(Map<String, dynamic>) parse) => json is List
    ? [
        for (final entry in json)
          if (entry is Map) parse(Map<String, dynamic>.from(entry)),
      ]
    : const [];

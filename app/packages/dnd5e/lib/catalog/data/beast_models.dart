import 'package:opentrpg_core/core/catalog/content_original.dart';

import '../../i18n/glossary_monsters.dart';
import 'beast_json.dart';
import 'beast_usage.dart';

export 'beast_detail.dart';
export 'beast_usage.dart';
export 'beast_json.dart' show beastSpeedOrder, formatBeastSpeeds, withSpeedTags;

class BeastSummary {
  const BeastSummary({
    required this.index,
    required this.name,
    this.size = '',
    this.challengeRating = 0,
    this.challengeRatingText = '0',
    this.armorClass = 10,
    this.hitPoints = 1,
    this.speeds = const {},
    this.speedTags = const {},
    this.type = 'beast',
    this.source,
    this.language,
    this.original,
  });

  factory BeastSummary.fromJson(Map<String, dynamic> json) => BeastSummary(
    language: contentLanguageOf(json),
    original: ContentOriginal.fromJson(json['original']),
    index: beastStr(json['index']),
    name: beastStr(json['name'], beastStr(json['index'])),
    size: beastStr(json['size']),
    challengeRating: beastDouble(json['challengeRating']),
    challengeRatingText: beastStr(json['challengeRatingText'], '0'),
    armorClass: beastInt(json['armorClass']) ?? 10,
    hitPoints: beastInt(json['hitPoints']) ?? 1,
    speeds: beastSpeedMap(json['speeds']),
    speedTags: beastSpeedTags(json['speeds']),
    type: beastStr(json['type'], 'beast'),
    source: beastStrOrNull(json['source']),
  );

  final String index;
  final String name;
  final String size;
  final double challengeRating;
  final String challengeRatingText;
  final int armorClass;
  final int hitPoints;

  final Map<String, int> speeds;

  final Map<String, List<String>> speedTags;

  final String type;

  final String? source;

  final String? language;
  final ContentOriginal? original;

  String get originalName => original?.name ?? name;

  String get displayName =>
      monsterName(name, index: index, contentLanguage: language, original: original);

  bool get isBeast => type.toLowerCase() == 'beast';

  bool get flies => (speeds['fly'] ?? 0) > 0;

  bool get swims => (speeds['swim'] ?? 0) > 0;
}

class BeastDamage {
  const BeastDamage({required this.dice, this.type});

  factory BeastDamage.fromJson(Map<String, dynamic> json) =>
      BeastDamage(dice: beastStr(json['dice']), type: beastStrOrNull(json['type']));

  final String dice;
  final String? type;
}

class BeastSave {
  const BeastSave({required this.dc, required this.ability});

  factory BeastSave.fromJson(Map<String, dynamic> json) =>
      BeastSave(dc: beastInt(json['dc']) ?? 10, ability: beastStr(json['ability']));

  final int dc;

  final String ability;
}

class BeastTrait {
  const BeastTrait({
    required this.name,
    this.description = '',
    this.save,
    this.usage,
    this.originalName,
  });

  factory BeastTrait.fromJson(Map<String, dynamic> json) => BeastTrait(
    name: beastStr(json['name']),
    description: beastStr(json['description']),
    save: json['save'] is Map ? BeastSave.fromJson(beastMap(json['save'])) : null,
    usage: BeastUsage.maybeFromJson(json['usage']),
    originalName: beastStrOrNull(json['originalName']),
  );

  final String name;
  final String description;
  final BeastSave? save;
  final BeastUsage? usage;
  final String? originalName;
}

class BeastAction {
  const BeastAction({
    required this.name,
    this.description = '',
    this.attackBonus,
    this.damage = const [],
    this.save,
    this.isMultiattack = false,
    this.usage,
    this.originalName,
  });

  factory BeastAction.fromJson(Map<String, dynamic> json) => BeastAction(
    name: beastStr(json['name']),
    description: beastStr(json['description']),
    attackBonus: beastInt(json['attackBonus']),
    damage: beastObjects(json['damage'], BeastDamage.fromJson),
    save: json['save'] is Map ? BeastSave.fromJson(beastMap(json['save'])) : null,
    isMultiattack: json['isMultiattack'] == true,
    usage: BeastUsage.maybeFromJson(json['usage']),
    originalName: beastStrOrNull(json['originalName']),
  );

  final String name;
  final String? originalName;
  final String description;
  final int? attackBonus;
  final List<BeastDamage> damage;
  final BeastSave? save;
  final bool isMultiattack;
  final BeastUsage? usage;

  String? get damageExpression =>
      damage.isEmpty ? null : damage.map((d) => d.dice).join('+').replaceAll('+-', '-');
}

import '../../models/json_support.dart';

class EntityInstalledItem {
  const EntityInstalledItem({required this.itemId, required this.name, this.enhancementName});
  factory EntityInstalledItem.fromJson(Map<String, dynamic> json) => EntityInstalledItem(
    itemId: jsonStr(json['itemId']),
    name: jsonStr(json['name']),
    enhancementName: jsonStrOrNull(json['enhancementName']),
  );
  final String itemId;
  final String name;
  final String? enhancementName;
}

class EntitySlot {
  const EntitySlot({
    required this.key,
    String? name,
    this.count = 1,
    this.kinds = const [],
    this.categories = const [],
    this.range,
    this.twoHanded = false,
    this.reloadLabels = const [],
    this.items = const [],
  }) : name = name ?? key;
  factory EntitySlot.fromJson(Map<String, dynamic> json) {
    final allowed = jsonMap(json['allowed']) ?? const {};
    return EntitySlot(
      key: jsonStr(json['key']),
      name: jsonStrOrNull(json['name']),
      count: jsonInt(json['count']) ?? 1,
      kinds: jsonStrings(allowed['kinds']),
      categories: jsonStrings(allowed['categories']),
      range: jsonStrOrNull(allowed['range']),
      twoHanded: json['wieldAs'] == 'twoHanded',
      reloadLabels: jsonStrings(json['reloadLabels']),
      items: jsonObjects(json['items'], EntityInstalledItem.fromJson),
    );
  }
  final String key;
  final String name;
  final int count;
  final List<String> kinds;
  final List<String> categories;
  final String? range;
  final bool twoHanded;
  final List<String> reloadLabels;
  final List<EntityInstalledItem> items;
  bool get full => items.length >= count;
}

class EntityToggle {
  const EntityToggle({
    required this.key,
    required this.name,
    this.on = false,
    this.size,
    this.blocksEntering = false,
  });
  factory EntityToggle.fromJson(Map<String, dynamic> json) => EntityToggle(
    key: jsonStr(json['key']),
    name: jsonStr(json['name']),
    on: jsonBool(json['on']),
    size: jsonStrOrNull(json['size']),
    blocksEntering: jsonBool(json['blocksEntering']),
  );
  final String key;
  final String name;
  final bool on;
  final String? size;
  final bool blocksEntering;
}

class EntityUpgradeUses {
  const EntityUpgradeUses({required this.used, required this.max, required this.recharge});
  factory EntityUpgradeUses.fromJson(Map<String, dynamic> json) => EntityUpgradeUses(
    used: jsonInt(json['used']) ?? 0,
    max: jsonInt(json['max']) ?? 0,
    recharge: jsonStr(json['recharge']),
  );
  final int used;
  final int max;
  final String recharge;
}

class EntityUpgrade {
  const EntityUpgrade({
    required this.index,
    required this.name,
    this.level = 0,
    this.installedEnhancement = false,
    this.enhancementText,
    this.uses,
  });
  factory EntityUpgrade.fromJson(Map<String, dynamic> json) => EntityUpgrade(
    index: jsonStr(json['index']),
    name: jsonStr(json['name']),
    level: jsonInt(json['level']) ?? 0,
    installedEnhancement: jsonBool(json['installedEnhancement']),
    enhancementText: jsonStrOrNull(json['enhancementText']),
    uses: jsonMap(json['resource']) == null
        ? null
        : EntityUpgradeUses.fromJson(jsonMap(json['resource'])!),
  );
  final String index;
  final String name;
  final int level;
  final bool installedEnhancement;
  final String? enhancementText;
  final EntityUpgradeUses? uses;
}

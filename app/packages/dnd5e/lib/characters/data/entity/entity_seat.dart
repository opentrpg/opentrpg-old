import '../../models/json_support.dart';

enum EntityRole {
  pilot,
  passenger;

  static EntityRole fromApi(Object? value) => value == 'passenger' ? passenger : pilot;
}

class EntityOccupant {
  const EntityOccupant({
    required this.characterId,
    required this.name,
    this.role = EntityRole.pilot,
    this.coverFromOutside = false,
  });
  factory EntityOccupant.fromJson(Map<String, dynamic> json) => EntityOccupant(
    characterId: jsonStr(json['characterId']),
    name: jsonStr(json['name']),
    role: EntityRole.fromApi(json['role']),
    coverFromOutside: jsonBool(json['coverFromOutside']),
  );
  final String characterId;
  final String name;
  final EntityRole role;
  final bool coverFromOutside;
}

class EntitySeat {
  const EntitySeat({
    required this.key,
    this.role = EntityRole.pilot,
    this.count = 1,
    this.free = 1,
    this.sizes = const [],
    this.fromLevel,
    this.available = true,
    this.enterCostLabel = '',
    this.exitCostLabel = '',
    this.coverFromOutside = false,
    this.coverText,
    this.occupants = const [],
  });
  factory EntitySeat.fromJson(Map<String, dynamic> json) => EntitySeat(
    key: jsonStr(json['key']),
    role: EntityRole.fromApi(json['role']),
    count: jsonInt(json['count']) ?? 1,
    free: jsonInt(json['free']) ?? 0,
    sizes: jsonStrings(json['sizes']),
    fromLevel: jsonInt(json['fromLevel']),
    available: jsonBool(json['available'], true),
    enterCostLabel: jsonStr(json['enterCostLabel']),
    exitCostLabel: jsonStr(json['exitCostLabel']),
    coverFromOutside: jsonBool(json['coverFromOutside']),
    coverText: jsonStrOrNull(json['coverText']),
    occupants: jsonObjects(json['occupants'], EntityOccupant.fromJson),
  );
  final String key;
  final EntityRole role;
  final int count;
  final int free;
  final List<String> sizes;
  final int? fromLevel;
  final bool available;
  final String enterCostLabel;
  final String exitCostLabel;
  final bool coverFromOutside;
  final String? coverText;
  final List<EntityOccupant> occupants;
}

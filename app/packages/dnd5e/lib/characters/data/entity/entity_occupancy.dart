import '../../models/json_support.dart';
import 'character_entity.dart';
import 'entity_parts.dart';
import 'entity_seat.dart';

class EntityOccupancy {
  const EntityOccupancy({
    required this.entity,
    required this.seatKey,
    this.role = EntityRole.pilot,
    this.coverFromOutside = false,
    this.coverText,
    this.attackAbility,
  });
  static EntityOccupancy? maybeFromJson(Object? raw) {
    final json = jsonMap(raw);
    final entity = jsonMap(json?['entity']);
    if (json == null || entity == null) return null;
    return EntityOccupancy(
      entity: CharacterEntity.fromJson(entity),
      seatKey: jsonStr(json['seatKey']),
      role: EntityRole.fromApi(json['role']),
      coverFromOutside: jsonBool(json['coverFromOutside']),
      coverText: jsonStrOrNull(json['coverText']),
      attackAbility: jsonStrOrNull(json['attackAbility']),
    );
  }

  final CharacterEntity entity;
  final String seatKey;
  final EntityRole role;
  final bool coverFromOutside;
  final String? coverText;
  final String? attackAbility;
  String get ownerCharacterId => entity.ownerCharacterId;
}

class EntityGrant {
  const EntityGrant({
    required this.key,
    required this.name,
    this.isForm = false,
    this.created = false,
    this.forms = const [],
    this.originalName,
  });
  factory EntityGrant.fromJson(Map<String, dynamic> json) => EntityGrant(
    key: jsonStr(json['key']),
    name: jsonStr(json['name']),
    isForm: json['kind'] == 'form',
    created: jsonBool(json['created']),
    forms: jsonObjects(json['forms'], EntityFormChoice.fromJson),
    originalName: jsonStrOrNull(json['originalName']),
  );
  final String key;
  final String name;
  final bool isForm;
  final bool created;
  final List<EntityFormChoice> forms;
  final String? originalName;
}

class EntityCombatInfo {
  const EntityCombatInfo({
    required this.entityId,
    required this.name,
    this.attacksLabel = '',
    this.attackAbility,
    this.attackAbilityChoices = const [],
    this.convertedActions = const [],
    this.notes = const [],
  });
  static EntityCombatInfo? maybeFromJson(Object? raw) {
    final json = jsonMap(raw);
    if (json == null) return null;
    return EntityCombatInfo(
      entityId: jsonStr(json['entityId']),
      name: jsonStr(json['name']),
      attacksLabel: jsonStr(json['attacksLabel']),
      attackAbility: jsonStrOrNull(json['attackAbility']),
      attackAbilityChoices: jsonStrings(json['attackAbilityChoices']),
      convertedActions: jsonObjects(json['convertedActions'], EntityLabel.fromJson),
      notes: jsonStrings(json['notes']),
    );
  }

  final String entityId;
  final String name;
  final String attacksLabel;
  final String? attackAbility;
  final List<String> attackAbilityChoices;
  final List<EntityLabel> convertedActions;
  final List<String> notes;
}
